<?php

namespace App\Http\Controllers;
use App\Services\FcmService;

use App\Models\Book;
use App\Models\Category;
use App\Models\Order;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

class DashboardController extends Controller
{
    public function showLogin()
    {
        if (Auth::check() && Auth::user()->role === 'admin') {
            return redirect()->route('dashboard');
        }

        return view('auth.login');
    }

    public function login(Request $request)
    {
        $credentials = $request->validate([
            'phone' => ['required', 'string'],
            'password' => ['required', 'string'],
        ]);

        if (! Auth::attempt($credentials)) {
            return back()
                ->withInput($request->only('phone'))
                ->withErrors(['phone' => 'رقم الهاتف أو كلمة المرور غير صحيحة.']);
        }

        $request->session()->regenerate();

        if (Auth::user()->role !== 'admin') {
            Auth::logout();
            $request->session()->invalidate();
            $request->session()->regenerateToken();

            return back()
                ->withInput($request->only('phone'))
                ->withErrors(['phone' => 'هذا الحساب لا يملك صلاحية الدخول إلى لوحة التحكم.']);
        }

        return redirect()->route('dashboard')->with('success', 'تم تسجيل الدخول بنجاح.');
    }

    public function logout(Request $request)
    {
        Auth::logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();

        return redirect()->route('login')->with('success', 'تم تسجيل الخروج بنجاح.');
    }

    public function index(Request $request)
    {
        $categories = Category::withCount('books')->orderBy('name_ar')->get();

        $booksQuery = Book::with('category')->latest();

        if ($request->filled('search')) {
            $search = trim($request->input('search'));
            $booksQuery->where(function ($q) use ($search) {
                $q->where('title', 'like', "%{$search}%")
                  ->orWhere('author', 'like', "%{$search}%");
            });
        }

        if ($request->filled('category_id')) {
            $booksQuery->where('category_id', $request->input('category_id'));
        }

        $books = $booksQuery->get();

        $orders = Order::with(['user', 'items.book'])
            ->latest()
            ->get();

        $stats = [
            'books_count' => Book::count(),
            'categories_count' => Category::count(),
            'orders_count' => Order::count(),
            'preparing_orders' => Order::where('status', 'preparing')->count(),
            'unpaid_orders' => Order::where('payment_status', 'unpaid')->count(),
        ];

        $admin = Auth::id() ? User::find(Auth::id()) : null;
        $notifications = $admin ? $admin->notifications()->latest()->take(15)->get() : collect();
        $unreadNotificationsCount = $admin ? $admin->unreadNotifications()->count() : 0;

        $borrowers = User::where('role', 'user')->orderBy('name')->get();

        return view('dashboard', compact(
            'borrowers',
            'categories',
            'books',
            'orders',
            'stats',
            'notifications',
            'unreadNotificationsCount'
        ));
    }

    public function markNotificationRead(string $id)
    {
        $admin = User::findOrFail(Auth::id());
        $notification = $admin->notifications()->where('id', $id)->firstOrFail();
        $notification->markAsRead();

        return back()->with('success', 'تم تحديد الإشعار كمقروء.');
    }

    public function markAllNotificationsRead()
    {
        $admin = User::findOrFail(Auth::id());
        $admin->unreadNotifications->markAsRead();

        return back()->with('success', 'تم تحديد جميع الإشعارات كمقروءة.');
    }

    public function storeCategory(Request $request)
    {
        $validated = $request->validate([
            'name_ar' => ['required', 'string', 'max:255'],
            'name_en' => ['required', 'string', 'max:255'],
        ]);

        Category::create($validated);

        return back()->with('success', 'تمت إضافة التصنيف بنجاح.');
    }

    public function destroyCategory(Category $category)
    {
        if ($category->books()->exists()) {
            return back()->with('error', 'لا يمكن حذف تصنيف يحتوي على كتب.');
        }

        $category->delete();

        return back()->with('success', 'تم حذف التصنيف بنجاح.');
    }

    public function storeBook(Request $request)
    {
        $validated = $request->validate([
            'title' => ['required', 'string', 'max:255'],
            'author' => ['required', 'string', 'max:255'],
            'category_id' => ['required', 'exists:categories,id'],
            'quantity' => ['required', 'integer', 'min:0'],
            'price' => ['required', 'numeric', 'min:0'],
            'description' => ['nullable', 'string'],
            'image' => ['nullable', 'image', 'max:2048'],
        ]);

        if ($request->hasFile('image')) {
            $validated['image'] = $request->file('image')->store('books', 'public');
        }

        Book::create($validated);

        return back()->with('success', 'تمت إضافة الكتاب بنجاح.');
    }

    public function destroyBook(Book $book)
    {
        if ($book->orderItems()->exists()) {
            return back()->with('error', 'لا يمكن حذف كتاب موجود ضمن طلبات سابقة.');
        }
        if ($book->image && Storage::disk('public')->exists($book->image)) {
            Storage::disk('public')->delete($book->image);
        }

        $book->delete();

        return back()->with('success', 'تم حذف الكتاب بنجاح.');
    }

    public function updateOrderStatus(Request $request, Order $order)
    {
        $validated = $request->validate([
            'status' => ['required', 'in:preparing,sent,received'],
        ]);

        $rank = ['preparing' => 1, 'sent' => 2, 'received' => 3];
        if ($rank[$validated['status']] < $rank[$order->status]) {
            return back()->with('error', 'لا يمكن إرجاع الطلب إلى حالة سابقة.');
        }

        DB::transaction(function () use ($order, $validated) {
            $order->refresh();

            $shouldDeduct = in_array($validated['status'], ['sent', 'received'], true)
                && ! $order->stock_deducted;

            $order->update([
                'status' => $validated['status'],
                'stock_deducted' => $shouldDeduct ? true : $order->stock_deducted,
            ]);

            if ($shouldDeduct) {
                $this->deductOrderStock($order);
            }
        });
        $statusAr = match ($validated['status']) {
            'sent' => 'تم إرسال طلبك',
            'received' => 'تم تأكيد استلام طلبك',
            default => 'طلبك قيد التجهيز',
        };
        FcmService::sendToUser($order->user, 'تحديث حالة الطلب', "{$statusAr} رقم #{$order->id}", ['order_id' => $order->id]);

        return back()->with('success', 'تم تحديث حالة الطلب بنجاح.');
    }

    public function updatePaymentStatus(Request $request, Order $order)
    {
        $validated = $request->validate([
            'payment_status' => ['required', 'in:unpaid,paid'],
        ]);

        try {
            $order->setPaid($validated['payment_status'] === 'paid');
        } catch (\Exception $e) {
            return back()->with('error', $e->getMessage());
        }

        return back()->with('success', 'تم تحديث حالة الدفع بنجاح.');
    }

    public function chargeWallet(Request $request)
    {
        $data = $request->validate([
            'user_id' => ['required', 'exists:users,id'],
            'amount' => ['required', 'numeric', 'min:1', 'max:10000000'],
        ]);
        $user = User::where('role', 'user')->findOrFail($data['user_id']);
        $user->increment('wallet_balance', $data['amount']);
        FcmService::sendToUser($user, 'شحن المحفظة', "تم شحن محفظتك بمبلغ {$data['amount']}");
        return back()->with('success', 'تم شحن المحفظة.');
    }

    protected function deductOrderStock(Order $order): void
    {
        $order->loadMissing('items.book');

        foreach ($order->items as $item) {
            if ($item->book) {
                $item->book->decrement('quantity', min($item->quantity, $item->book->quantity));
            }
        }
    }
}