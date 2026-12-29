
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>لوحة تحكم المكتبة - استعارة الكتب</title>
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-slate-100 text-slate-800 antialiased">

    <header class="bg-white border-b border-slate-200 sticky top-0 z-10">
        <div class="max-w-7xl mx-auto px-4 py-4 flex items-center justify-between">
            <div>
                <h1 class="text-xl font-bold text-slate-900">لوحة تحكم المكتبة</h1>
                <p class="text-xs text-slate-500">إدارة التصنيفات، الكتب، وطلبات الاستعارة</p>
            </div>
            <div class="flex items-center gap-3">
                <span class="text-xs bg-indigo-50 text-indigo-700 px-3 py-1 rounded-full font-medium">
                    {{ auth()->user()->name ?? 'Admin' }}
                </span>
                <form action="{{ route('logout') }}" method="POST">
                    @csrf
                    <button type="submit"
                        class="text-xs bg-rose-50 hover:bg-rose-100 text-rose-700 px-3 py-1.5 rounded-lg font-medium transition">
                        تسجيل الخروج
                    </button>
                </form>
            </div>
        </div>
    </header>

    <main class="max-w-7xl mx-auto px-4 py-6 space-y-8">

        {{-- رسائل النجاح والخطأ --}}
        @if (session('success'))
            <div class="bg-emerald-50 border border-emerald-200 text-emerald-800 px-4 py-3 rounded-xl text-sm">
                {{ session('success') }}
            </div>
        @endif

        @if (session('error'))
            <div class="bg-rose-50 border border-rose-200 text-rose-800 px-4 py-3 rounded-xl text-sm">
                {{ session('error') }}
            </div>
        @endif

        @if ($errors->any())
            <div class="bg-rose-50 border border-rose-200 text-rose-800 px-4 py-3 rounded-xl text-sm">
                <ul class="list-disc list-inside space-y-1">
                    @foreach ($errors->all() as $error)
                        <li>{{ $error }}</li>
                    @endforeach
                </ul>
            </div>
        @endif

        {{-- بطاقات الإحصائيات --}}
        <section class="grid grid-cols-2 md:grid-cols-5 gap-4">
            <div class="bg-white p-4 rounded-2xl border border-slate-200 shadow-sm">
                <p class="text-xs text-slate-500">إجمالي الكتب</p>
                <p class="text-2xl font-bold text-slate-900 mt-1">{{ $stats['books_count'] }}</p>
            </div>
            <div class="bg-white p-4 rounded-2xl border border-slate-200 shadow-sm">
                <p class="text-xs text-slate-500">التصنيفات</p>
                <p class="text-2xl font-bold text-slate-900 mt-1">{{ $stats['categories_count'] }}</p>
            </div>
            <div class="bg-white p-4 rounded-2xl border border-slate-200 shadow-sm">
                <p class="text-xs text-slate-500">إجمالي الطلبات</p>
                <p class="text-2xl font-bold text-slate-900 mt-1">{{ $stats['orders_count'] }}</p>
            </div>
            <div class="bg-white p-4 rounded-2xl border border-slate-200 shadow-sm">
                <p class="text-xs text-slate-500">قيد التجهيز</p>
                <p class="text-2xl font-bold text-amber-600 mt-1">{{ $stats['preparing_orders'] }}</p>
            </div>
            <div class="bg-white p-4 rounded-2xl border border-slate-200 shadow-sm">
                <p class="text-xs text-slate-500">غير مدفوعة</p>
                <p class="text-2xl font-bold text-rose-600 mt-1">{{ $stats['unpaid_orders'] }}</p>
            </div>
        </section>

        {{-- قسم التصنيفات وإضافة كتاب --}}
        <section class="grid grid-cols-1 lg:grid-cols-3 gap-6">

            {{-- إدارة التصنيفات --}}
            <div class="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm space-y-4">
                <h2 class="text-base font-bold text-slate-900">التصنيفات</h2>

                <form action="{{ route('categories.store') }}" method="POST" class="space-y-3">
                    @csrf
                    <div>
                        <label class="block text-xs font-medium text-slate-700 mb-1">الاسم بالعربية</label>
                        <input type="text" name="name_ar" required
                            class="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-indigo-500"
                            placeholder="مثال: روايات">
                    </div>
                    <div>
                        <label class="block text-xs font-medium text-slate-700 mb-1">الاسم بالإنجليزية</label>
                        <input type="text" name="name_en" required
                            class="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-indigo-500"
                            placeholder="مثال: Novels">
                    </div>
                    <button type="submit"
                        class="w-full bg-indigo-600 hover:bg-indigo-700 text-white text-sm font-medium py-2 rounded-lg transition">
                        إضافة تصنيف
                    </button>
                </form>

                <div class="divide-y divide-slate-100 pt-2 max-h-60 overflow-y-auto">
                    @forelse ($categories as $category)
                        <div class="py-2.5 flex items-center justify-between text-sm">
                            <div>
                                <span class="font-medium text-slate-800">{{ $category->name_ar }}</span>
                                <span class="text-xs text-slate-400">({{ $category->name_en }})</span>
                                <span class="text-xs bg-slate-100 text-slate-600 px-2 py-0.5 rounded-full mr-1">
                                    {{ $category->books_count }} كتاب
                                </span>
                            </div>
                            <form action="{{ route('categories.destroy', $category) }}" method="POST"
                                onsubmit="return confirm('حذف هذا التصنيف؟');">
                                @csrf
                                @method('DELETE')
                                <button type="submit" class="text-xs text-rose-600 hover:underline">حذف</button>
                            </form>
                        </div>
                    @empty
                        <p class="text-xs text-slate-400 py-4 text-center">لا توجد تصنيفات بعد.</p>
                    @endforelse
                </div>
            </div>

            {{-- إضافة كتاب جديد --}}
            <div class="lg:col-span-2 bg-white p-5 rounded-2xl border border-slate-200 shadow-sm space-y-4">
                <h2 class="text-base font-bold text-slate-900">إضافة كتاب جديد</h2>

                <form action="{{ route('books.store') }}" method="POST" enctype="multipart/form-data"
                    class="grid grid-cols-1 sm:grid-cols-2 gap-4">
                    @csrf

                    <div>
                        <label class="block text-xs font-medium text-slate-700 mb-1">عنوان الكتاب</label>
                        <input type="text" name="title" required
                            class="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-indigo-500">
                    </div>

                    <div>
                        <label class="block text-xs font-medium text-slate-700 mb-1">المؤلف</label>
                        <input type="text" name="author" required
                            class="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-indigo-500">
                    </div>

                    <div>
                        <label class="block text-xs font-medium text-slate-700 mb-1">التصنيف</label>
                        <select name="category_id" required
                            class="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm bg-white focus:outline-none focus:border-indigo-500">
                            <option value="">اختر تصنيفاً</option>
                            @foreach ($categories as $category)
                                <option value="{{ $category->id }}">{{ $category->name_ar }} ({{ $category->name_en }})</option>
                            @endforeach
                        </select>
                    </div>

                    <div class="grid grid-cols-2 gap-3">
                        <div>
                            <label class="block text-xs font-medium text-slate-700 mb-1">الكمية</label>
                            <input type="number" name="quantity" min="0" value="1" required
                                class="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-indigo-500">
                        </div>
                        <div>
                            <label class="block text-xs font-medium text-slate-700 mb-1">السعر</label>
                            <input type="number" name="price" step="0.01" min="0" value="0" required
                                class="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-indigo-500">
                        </div>
                    </div>

                    <div class="sm:col-span-2">
                        <label class="block text-xs font-medium text-slate-700 mb-1">صورة الغلاف (اختياري)</label>
                        <input type="file" name="image" accept="image/*"
                            class="w-full border border-slate-300 rounded-lg px-3 py-1.5 text-xs bg-slate-50">
                    </div>

                    <div class="sm:col-span-2">
                        <label class="block text-xs font-medium text-slate-700 mb-1">الوصف (اختياري)</label>
                        <textarea name="description" rows="2"
                            class="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-indigo-500"></textarea>
                    </div>

                    <div class="sm:col-span-2">
                        <button type="submit"
                            class="bg-slate-900 hover:bg-slate-800 text-white text-sm font-medium px-6 py-2.5 rounded-lg transition">
                            حفظ الكتاب
                        </button>
                    </div>
                </form>
            </div>
        </section>

        {{-- جدول الكتب --}}
        <section class="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm space-y-4">
            <h2 class="text-base font-bold text-slate-900">قائمة الكتب</h2>

            <div class="overflow-x-auto">
                <table class="w-full text-right text-sm border-collapse">
                    <thead>
                        <tr class="border-b border-slate-200 text-slate-500 text-xs">
                            <th class="py-2.5 px-3">الكتاب</th>
                            <th class="py-2.5 px-3">المؤلف</th>
                            <th class="py-2.5 px-3">التصنيف</th>
                            <th class="py-2.5 px-3">الكمية</th>
                            <th class="py-2.5 px-3">السعر</th>
                            <th class="py-2.5 px-3">إجراء</th>
                        </tr>
                    </thead>
                    <tbody class="divide-y divide-slate-100">
                        @forelse ($books as $book)
                            <tr>
                                <td class="py-2.5 px-3 font-medium text-slate-900 flex items-center gap-2">
                                    @if ($book->image)
                                        <img src="{{ asset('storage/' . $book->image) }}" alt="{{ $book->title }}"
                                            class="w-9 h-11 object-cover rounded border border-slate-200">
                                    @endif
                                    <span>{{ $book->title }}</span>
                                </td>
                                <td class="py-2.5 px-3 text-slate-600">{{ $book->author }}</td>
                                <td class="py-2.5 px-3 text-slate-600">{{ $book->category?->name_ar ?? '-' }}</td>
                                <td class="py-2.5 px-3">
                                    <span class="px-2 py-0.5 rounded-full text-xs {{ $book->quantity > 0 ? 'bg-emerald-50 text-emerald-700' : 'bg-rose-50 text-rose-700' }}">
                                        {{ $book->quantity }}
                                    </span>
                                </td>
                                <td class="py-2.5 px-3 text-slate-700">{{ number_format($book->price, 2) }}</td>
                                <td class="py-2.5 px-3">
                                    <form action="{{ route('books.destroy', $book) }}" method="POST"
                                        onsubmit="return confirm('حذف هذا الكتاب؟');">
                                        @csrf
                                        @method('DELETE')
                                        <button type="submit" class="text-xs text-rose-600 hover:underline">حذف</button>
                                    </form>
                                </td>
                            </tr>
                        @empty
                            <tr>
                                <td colspan="6" class="py-6 text-center text-slate-400 text-xs">لا توجد كتب مضافة حالياً.</td>
                            </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
        </section>

        {{-- جدول الطلبات --}}
        <section class="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm space-y-4">
            <h2 class="text-base font-bold text-slate-900">طلبات الاستعارة</h2>

            <div class="overflow-x-auto">
                <table class="w-full text-right text-sm border-collapse">
                    <thead>
                        <tr class="border-b border-slate-200 text-slate-500 text-xs">
                            <th class="py-2.5 px-3">#</th>
                            <th class="py-2.5 px-3">المستخدم</th>
                            <th class="py-2.5 px-3">الموقع</th>
                            <th class="py-2.5 px-3">الكتب ومواعيد الإرجاع</th>
                            <th class="py-2.5 px-3">الإجمالي</th>
                            <th class="py-2.5 px-3">حالة الطلب</th>
                            <th class="py-2.5 px-3">حالة الدفع</th>
                        </tr>
                    </thead>
                    <tbody class="divide-y divide-slate-100">
                        @forelse ($orders as $order)
                            <tr class="align-top">
                                <td class="py-3 px-3 font-medium">#{{ $order->id }}</td>
                                <td class="py-3 px-3">
                                    <div class="font-medium text-slate-900">{{ $order->user?->name ?? '-' }}</div>
                                    <div class="text-xs text-slate-500">{{ $order->user?->phone ?? '' }}</div>
                                </td>
                                <td class="py-3 px-3 text-slate-600 text-xs">{{ $order->location }}</td>
                                <td class="py-3 px-3 text-xs space-y-1">
                                    @foreach ($order->items as $item)
                                        <div class="bg-slate-50 px-2 py-1 rounded">
                                            <span class="font-medium">{{ $item->book?->title ?? 'كتاب #' . $item->book_id }}</span>
                                            <span>× {{ $item->quantity }}</span>
                                            @if ($item->return_date)
                                                <span class="text-slate-500">(إرجاع: {{ $item->return_date }})</span>
                                            @endif
                                        </div>
                                    @endforeach
                                </td>
                                <td class="py-3 px-3 font-medium text-slate-800">{{ number_format($order->total_price, 2) }}</td>
                                <td class="py-3 px-3">
                                    <form action="{{ route('orders.status', $order) }}" method="POST" class="flex items-center gap-1.5">
                                        @csrf
                                        @method('PATCH')
                                        <select name="status" class="border border-slate-300 rounded px-2 py-1 text-xs bg-white">
                                            <option value="preparing" @selected($order->status === 'preparing')>preparing</option>
                                            <option value="sent" @selected($order->status === 'sent')>sent</option>
                                            <option value="received" @selected($order->status === 'received')>received</option>
                                        </select>
                                        <button type="submit" class="bg-indigo-600 text-white text-xs px-2.5 py-1 rounded hover:bg-indigo-700">
                                            تحديث
                                        </button>
                                    </form>
                                </td>
                                <td class="py-3 px-3">
                                    <form action="{{ route('orders.payment-status', $order) }}" method="POST" class="flex items-center gap-1.5">
                                        @csrf
                                        @method('PATCH')
                                        <select name="payment_status" class="border border-slate-300 rounded px-2 py-1 text-xs bg-white">
                                            <option value="unpaid" @selected($order->payment_status === 'unpaid')>unpaid</option>
                                            <option value="paid" @selected($order->payment_status === 'paid')>paid</option>
                                        </select>
                                        <button type="submit" class="bg-slate-800 text-white text-xs px-2.5 py-1 rounded hover:bg-slate-700">
                                            تحديث
                                        </button>
                                    </form>
                                </td>
                            </tr>
                        @empty
                            <tr>
                                <td colspan="7" class="py-6 text-center text-slate-400 text-xs">لا توجد طلبات حتى الآن.</td>
                            </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
        </section>

    </main>

</body>
</html>