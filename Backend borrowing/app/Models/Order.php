<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Order extends Model
{
    protected $fillable = [
        'user_id',
        'location',
        'payment_info',
        'status',
        'payment_status',
        'total_price',
        'stock_deducted',
    ];

    protected $casts = [
        'stock_deducted' => 'boolean',
    ];

    // الدفع من المحفظة: paid يخصم من الرصيد، و unpaid يعيد المبلغ
    public function setPaid(bool $paid): void
    {
        \Illuminate\Support\Facades\DB::transaction(function () use ($paid) {
            $order = self::lockForUpdate()->findOrFail($this->id);
            $status = $paid ? 'paid' : 'unpaid';

            if ($order->payment_status !== $status) {
                $user = User::lockForUpdate()->findOrFail($order->user_id);

                if ($paid && $user->wallet_balance < $order->total_price) {
                    throw new \Exception('رصيد المحفظة غير كافٍ');
                }

                $paid
                    ? $user->decrement('wallet_balance', $order->total_price)
                    : $user->increment('wallet_balance', $order->total_price);

                $order->update(['payment_status' => $status]);
            }

            $this->payment_status = $status;
            $this->syncOriginalAttribute('payment_status');
        });
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function items()
    {
        return $this->hasMany(OrderItem::class);
    }
}