<?php

namespace App\Http\Controllers\Api;
use App\Services\FcmService;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;

class WalletController extends Controller
{
    public function users()
    {
        return response()->json([
            'status' => true,
            'users' => User::where('role', 'user')->orderBy('name')->get(),
        ]);
    }

    public function charge(Request $request, $id)
    {
        $data = $request->validate(['amount' => 'required|numeric|min:1|max:10000000']);
        $user = User::where('role', 'user')->findOrFail($id);
        $user->increment('wallet_balance', $data['amount']);
        FcmService::sendToUser($user, 'شحن المحفظة', "تم شحن محفظتك بمبلغ {$data['amount']}");


        return response()->json([
            'status' => true,
            'message' => 'تم شحن المحفظة',
            'user' => $user->fresh(),
        ]);
    }
}
