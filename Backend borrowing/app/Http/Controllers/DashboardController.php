<?php

namespace App\Http\Controllers;

use App\Models\Book;
use App\Models\Category;
use App\Models\Order;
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

        if (! Auth::attempt(['phone' => $credentials['phone'], 'password' => $credentials['password']])) {
            return back()
                ->withInput($request->only('phone'))
                ->with('error', 'بيانات الدخول غير صحيحة.');
        }

        $request->session()->regenerate();

        if (Auth::user()->role !== 'admin') {
            Auth::logout();
            $request->session()->invalidate();
            $request->session()->regenerateToken();

            return back()
                ->withInput($request->only('phone'))
                ->with('error', 'غير مصرح لك بالوصول، هذه الصلاحية لصاحب المكتبة فقط.');
        }

        return redirect()->route('dashboard')->with('success', 'تم تسجيل الدخول بنجاح.');
    }

    public function logout(Request $request)
    {
        Auth::logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();

        return redirect()->route('login')->with('success', 'تم تسجيل الخروج.');
    }

    public function index()
    {
        $stats = [
            'books_count' => Book::count(),
            'categories_count' => Category::count(),
            'orders_count' => Order::count(),
            'preparing_orders' => Order::where('status', 'preparing')->count(),
            'unpaid_orders' => Order::where('payment_status', 'unpaid')->count(),
        ];

        $categories = Category::withCount('books')->latest()->get();
        $books = Book::with('category')->latest()->get();
        $orders = Order::with(['user', 'items.book'])->latest()->get();

        return view('dashboard', compact('stats', 'categories', 'books', 'orders'));
    }

    public function storeCategory(Request $request)
    {
        $data = $request->validate([
            'name_ar' => ['required', 'string', 'max:255'],
            'name_en' => ['required', 'string', 'max:255'],
        ]);

        Category::create($data);

        return back()->with('success', 'تمت إضافة التصنيف بنجاح.');
    }

    public function destroyCategory(Category $category)
    {
        $category->delete();

        return back()->with('success', 'تم حذف التصنيف.');
    }

    public function storeBook(Request $request)
    {
        $data = $request->validate([
            'category_id' => ['required', 'exists:categories,id'],
            'title' => ['required', 'string', 'max:255'],
            'author' => ['required', 'string', 'max:255'],
            'quantity' => ['required', 'integer', 'min:0'],
            'price' => ['required', 'numeric', 'min:0'],
            'description' => ['nullable', 'string'],
            'image' => ['nullable', 'image', 'max:2048'],
        ]);

        if ($request->hasFile('image')) {
            $data['image'] = $request->file('image')->store('books', 'public');
        }

        Book::create($data);

        return back()->with('success', 'تمت إضافة الكتاب بنجاح.');
    }

    public function destroyBook(Book $book)
    {
        if ($book->image) {
            Storage::disk('public')->delete($book->image);
        }

        $book->delete();

        return back()->with('success', 'تم حذف الكتاب.');
    }

    public function updateOrderStatus(Request $request, Order $order)
    {
        $data = $request->validate([
            'status' => ['required', 'in:preparing,sent,received'],
        ]);

        try {
            DB::transaction(function () use ($order, $data) {
                $order->load('items');

                if (in_array($data['status'], ['sent', 'received']) && ! $order->stock_deducted) {
                    foreach ($order->items as $item) {
                        $book = Book::lockForUpdate()->findOrFail($item->book_id);

                        if ($book->quantity < $item->quantity) {
                            throw new \Exception("لا يوجد كمية كافية في المخزون للكتاب: {$book->title}");
                        }

                        $book->decrement('quantity', $item->quantity);
                    }

                    $order->stock_deducted = true;
                }

                $order->status = $data['status'];
                $order->save();
            });

            return back()->with('success', 'تم تحديث حالة الطلبية بنجاح.');
        } catch (\Exception $e) {
            return back()->with('error', $e->getMessage());
        }
    }

    public function updatePaymentStatus(Request $request, Order $order)
    {
        $data = $request->validate([
            'payment_status' => ['required', 'in:unpaid,paid'],
        ]);

        $order->update(['payment_status' => $data['payment_status']]);

        return back()->with('success', 'تم تحديث حالة الدفع بنجاح.');
    }
}