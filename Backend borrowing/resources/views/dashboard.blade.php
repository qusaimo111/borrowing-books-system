<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>لوحة تحكم المكتبة - استعارة الكتب</title>
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-slate-100 text-slate-800 antialiased">

    <header class="bg-white border-b border-slate-200 sticky top-0 z-20">
        <div class="max-w-7xl mx-auto px-4 py-4 flex items-center justify-between">
            <div>
                <h1 class="text-xl font-bold text-slate-900">لوحة تحكم المكتبة</h1>
                <p class="text-xs text-slate-500">إدارة التصنيفات، الكتب، وطلبات الاستعارة</p>
            </div>

            <div class="flex items-center gap-3">
                {{-- أيقونة الإشعارات --}}
                <div class="relative">
                    <button type="button" onclick="toggleNotificationsMenu()"
                        class="relative p-2 rounded-lg border border-slate-200 hover:bg-slate-50 text-slate-700 transition"
                        title="الإشعارات">
                        <svg class="w-5 h-5" fill="none" stroke="currentColor" stroke-width="1.8" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round"
                                d="M15 17h5l-1.405-1.405A2.032 2.032 0 0118 14.158V11a6.002 6.002 0 00-4-5.659V5a2 2 0 10-4 0v.341C7.67 6.165 6 8.388 6 11v3.159c0 .538-.214 1.055-.595 1.436L4 17h5m6 0v1a3 3 0 11-6 0v-1m6 0H9" />
                        </svg>
                        @if ($unreadNotificationsCount > 0)
                            <span class="absolute -top-1.5 -right-1.5 bg-rose-600 text-white text-[10px] font-bold min-w-[18px] h-[18px] px-1 rounded-full flex items-center justify-center">
                                {{ $unreadNotificationsCount }}
                            </span>
                        @endif
                    </button>

                    {{-- قائمة الإشعارات المنسدلة --}}
                    <div id="notificationsMenu"
                        class="hidden absolute left-0 mt-2 w-80 sm:w-96 bg-white border border-slate-200 rounded-2xl shadow-xl z-30 overflow-hidden">
                        <div class="px-4 py-3 bg-slate-50 border-b border-slate-200 flex items-center justify-between">
                            <span class="text-sm font-bold text-slate-900">
                                الإشعارات ({{ $unreadNotificationsCount }} جديد)
                            </span>
                            @if ($unreadNotificationsCount > 0)
                                <form action="{{ route('notifications.read-all') }}" method="POST">
                                    @csrf
                                    <button type="submit" class="text-xs text-indigo-600 hover:underline font-medium">
                                        قراءة الكل
                                    </button>
                                </form>
                            @endif
                        </div>

                        <div class="max-h-80 overflow-y-auto divide-y divide-slate-100">
                            @forelse ($notifications as $notification)
                                @php
                                    $data = is_array($notification->data)
                                        ? $notification->data
                                        : (json_decode($notification->data, true) ?? []);
                                    $title = $data['title'] ?? $data['message'] ?? $data['body'] ?? class_basename($notification->type);
                                    $body = isset($data['title']) ? ($data['message'] ?? $data['body'] ?? '') : '';
                                @endphp
                                <div class="p-3.5 text-xs flex items-start justify-between gap-2 {{ is_null($notification->read_at) ? 'bg-indigo-50/50' : 'bg-white' }}">
                                    <div class="space-y-1">
                                        <p class="font-semibold text-slate-900">{{ $title }}</p>
                                        @if ($body)
                                            <p class="text-slate-600 leading-relaxed">{{ $body }}</p>
                                        @endif
                                        <p class="text-[11px] text-slate-400">
                                            {{ $notification->created_at?->diffForHumans() }}
                                        </p>
                                    </div>
                                    @if (is_null($notification->read_at))
                                        <form action="{{ route('notifications.read', $notification->id) }}" method="POST">
                                            @csrf
                                            @method('PATCH')
                                            <button type="submit"
                                                class="text-[11px] bg-indigo-600 hover:bg-indigo-700 text-white px-2 py-1 rounded whitespace-nowrap">
                                                مقروء
                                            </button>
                                        </form>
                                    @else
                                        <span class="text-[11px] text-emerald-600 whitespace-nowrap">مقروء</span>
                                    @endif
                                </div>
                            @empty
                                <div class="p-6 text-center text-xs text-slate-400">
                                    لا توجد إشعارات حالياً.
                                </div>
                            @endforelse
                        </div>
                    </div>
                </div>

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
        <section class="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm space-y-4">
            <h2 class="text-base font-bold text-slate-900">شحن المحفظة</h2>
            <form action="{{ route('wallet.charge') }}" method="POST" class="flex flex-wrap gap-2">
                @csrf
                <select name="user_id" required class="border border-slate-300 rounded px-2 py-1">
                    @foreach ($borrowers as $borrower)
                        <option value="{{ $borrower->id }}">{{ $borrower->name }} - {{ $borrower->phone }} (الرصيد: {{ $borrower->wallet_balance }})</option>
                    @endforeach
                </select>
                <input type="number" name="amount" min="1" required placeholder="المبلغ" class="border border-slate-300 rounded px-2 py-1">
                <button class="bg-slate-900 text-white rounded px-4 py-1">شحن</button>
            </form>
        </section>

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

        {{-- جدول الكتب + البحث والفلترة + التفاصيل --}}
        <section class="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm space-y-4">
            <div class="flex flex-col md:flex-row md:items-center md:justify-between gap-3">
                <h2 class="text-base font-bold text-slate-900">قائمة الكتب</h2>

                <form action="{{ route('dashboard') }}" method="GET" class="flex flex-wrap items-center gap-2">
                    <input type="text" name="search" value="{{ request('search') }}"
                        placeholder="ابحث باسم الكتاب أو المؤلف..."
                        class="border border-slate-300 rounded-lg px-3 py-1.5 text-xs focus:outline-none focus:border-indigo-500 w-52">

                    <select name="category_id"
                        class="border border-slate-300 rounded-lg px-3 py-1.5 text-xs bg-white focus:outline-none focus:border-indigo-500">
                        <option value="">كل التصنيفات</option>
                        @foreach ($categories as $category)
                            <option value="{{ $category->id }}" @selected((string) request('category_id') === (string) $category->id)>
                                {{ $category->name_ar }}
                            </option>
                        @endforeach
                    </select>

                    <button type="submit"
                        class="bg-indigo-600 hover:bg-indigo-700 text-white text-xs font-medium px-3.5 py-1.5 rounded-lg transition">
                        بحث
                    </button>

                    @if (request()->filled('search') || request()->filled('category_id'))
                        <a href="{{ route('dashboard') }}"
                            class="bg-slate-100 hover:bg-slate-200 text-slate-700 text-xs font-medium px-3 py-1.5 rounded-lg transition">
                            إعادة ضبط
                        </a>
                    @endif
                </form>
            </div>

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
                                    <div class="flex items-center gap-3">
                                        <button type="button"
                                            class="book-details-btn text-xs text-indigo-600 hover:underline font-medium"
                                            data-title="{{ $book->title }}"
                                            data-author="{{ $book->author }}"
                                            data-category="{{ $book->category?->name_ar ?? '-' }}"
                                            data-quantity="{{ $book->quantity }}"
                                            data-price="{{ number_format($book->price, 2) }}"
                                            data-description="{{ $book->description ?? 'لا يوجد وصف لهذا الكتاب.' }}"
                                            data-image="{{ $book->image ? asset('storage/' . $book->image) : '' }}">
                                            تفاصيل
                                        </button>

                                        <form action="{{ route('books.destroy', $book) }}" method="POST"
                                            onsubmit="return confirm('حذف هذا الكتاب؟');">
                                            @csrf
                                            @method('DELETE')
                                            <button type="submit" class="text-xs text-rose-600 hover:underline">حذف</button>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                        @empty
                            <tr>
                                <td colspan="6" class="py-6 text-center text-slate-400 text-xs">لا توجد كتب مطابقة للبحث.</td>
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

    {{-- نافذة تفاصيل الكتاب --}}
    <div id="bookDetailsModal"
        class="hidden fixed inset-0 bg-slate-900/50 z-40 flex items-center justify-center p-4"
        onclick="if (event.target === this) closeBookDetails()">
        <div class="bg-white rounded-2xl border border-slate-200 shadow-xl max-w-lg w-full overflow-hidden">
            <div class="px-5 py-3.5 border-b border-slate-200 flex items-center justify-between">
                <h3 id="modalBookTitle" class="font-bold text-slate-900 text-base"></h3>
                <button type="button" onclick="closeBookDetails()"
                    class="text-slate-400 hover:text-slate-700 text-lg leading-none">&times;</button>
            </div>

            <div class="p-5 space-y-4 text-sm">
                <div class="flex flex-col sm:flex-row gap-4 items-start">
                    <img id="modalBookImage" src="" alt=""
                        class="hidden w-28 h-36 object-cover rounded-xl border border-slate-200 shrink-0">
                    <div id="modalBookNoImage"
                        class="w-28 h-36 rounded-xl bg-slate-100 border border-slate-200 flex items-center justify-center text-xs text-slate-400 shrink-0">
                        بدون صورة
                    </div>

                    <div class="space-y-1.5 text-xs flex-1">
                        <p><span class="font-semibold text-slate-700">المؤلف:</span> <span id="modalBookAuthor" class="text-slate-600"></span></p>
                        <p><span class="font-semibold text-slate-700">التصنيف:</span> <span id="modalBookCategory" class="text-slate-600"></span></p>
                        <p><span class="font-semibold text-slate-700">الكمية:</span> <span id="modalBookQuantity" class="text-slate-600"></span></p>
                        <p><span class="font-semibold text-slate-700">السعر:</span> <span id="modalBookPrice" class="text-slate-600"></span></p>
                    </div>
                </div>

                <div class="border-t border-slate-100 pt-3">
                    <p class="text-xs font-semibold text-slate-700 mb-1">الوصف:</p>
                    <p id="modalBookDescription" class="text-xs text-slate-600 leading-relaxed whitespace-pre-line"></p>
                </div>
            </div>

            <div class="px-5 py-3 bg-slate-50 border-t border-slate-200 flex justify-end">
                <button type="button" onclick="closeBookDetails()"
                    class="bg-slate-800 hover:bg-slate-700 text-white text-xs font-medium px-4 py-1.5 rounded-lg">
                    إغلاق
                </button>
            </div>
        </div>
    </div>

    <script>
        function toggleNotificationsMenu() {
            const menu = document.getElementById('notificationsMenu');
            menu.classList.toggle('hidden');
        }

        document.addEventListener('click', function (e) {
            const menu = document.getElementById('notificationsMenu');
            const bellBtn = e.target.closest('button[onclick="toggleNotificationsMenu()"]');
            if (!bellBtn && menu && !menu.contains(e.target)) {
                menu.classList.add('hidden');
            }
        });

        document.addEventListener('click', function (e) {
            const btn = e.target.closest('.book-details-btn');
            if (!btn) return;

            document.getElementById('modalBookTitle').textContent = btn.dataset.title || '';
            document.getElementById('modalBookAuthor').textContent = btn.dataset.author || '';
            document.getElementById('modalBookCategory').textContent = btn.dataset.category || '';
            document.getElementById('modalBookQuantity').textContent = btn.dataset.quantity || '';
            document.getElementById('modalBookPrice').textContent = btn.dataset.price || '';
            document.getElementById('modalBookDescription').textContent = btn.dataset.description || '';

            const img = document.getElementById('modalBookImage');
            const noImg = document.getElementById('modalBookNoImage');
            const imageUrl = btn.dataset.image || '';

            if (imageUrl) {
                img.src = imageUrl;
                img.alt = btn.dataset.title || '';
                img.classList.remove('hidden');
                noImg.classList.add('hidden');
            } else {
                img.classList.add('hidden');
                noImg.classList.remove('hidden');
            }

            document.getElementById('bookDetailsModal').classList.remove('hidden');
        });

        function closeBookDetails() {
            document.getElementById('bookDetailsModal').classList.add('hidden');
        }
    </script>

</body>
</html>