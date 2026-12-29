<?php

use App\Http\Controllers\DashboardController;
use App\Http\Middleware\AdminDashboard;
use Illuminate\Support\Facades\Route;

Route::get('/login', [DashboardController::class, 'showLogin'])->name('login');
Route::post('/login', [DashboardController::class, 'login'])->name('login.submit');

Route::middleware(AdminDashboard::class)->group(function () {
    Route::get('/', [DashboardController::class, 'index'])->name('dashboard');
    Route::post('/logout', [DashboardController::class, 'logout'])->name('logout');

    Route::patch('/notifications/{id}/read', [DashboardController::class, 'markNotificationRead'])->name('notifications.read');
    Route::post('/notifications/read-all', [DashboardController::class, 'markAllNotificationsRead'])->name('notifications.read-all');

    Route::post('/wallet/charge', [DashboardController::class, 'chargeWallet'])->name('wallet.charge');

    Route::post('/categories', [DashboardController::class, 'storeCategory'])->name('categories.store');
    Route::delete('/categories/{category}', [DashboardController::class, 'destroyCategory'])->name('categories.destroy');

    Route::post('/books', [DashboardController::class, 'storeBook'])->name('books.store');
    Route::delete('/books/{book}', [DashboardController::class, 'destroyBook'])->name('books.destroy');

    Route::patch('/orders/{order}/status', [DashboardController::class, 'updateOrderStatus'])->name('orders.status');
    Route::patch('/orders/{order}/payment-status', [DashboardController::class, 'updatePaymentStatus'])->name('orders.payment-status');
});