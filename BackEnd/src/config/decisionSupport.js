export const DECISION_CRITERIA = Object.freeze({
  driver: Object.freeze([
    Object.freeze({ key: 'rating', label: 'Rating rata-rata', type: 'benefit', weight: 0.25, unit: 'bintang' }),
    Object.freeze({ key: 'completedOrders', label: 'Pesanan selesai', type: 'benefit', weight: 0.20, unit: 'pesanan' }),
    Object.freeze({ key: 'completionRate', label: 'Persentase pesanan selesai', type: 'benefit', weight: 0.20, unit: '%' }),
    Object.freeze({ key: 'onTimePickupRate', label: 'Ketepatan waktu penjemputan', type: 'benefit', weight: 0.20, unit: '%' }),
    Object.freeze({ key: 'cancellationRate', label: 'Persentase pembatalan oleh Driver', type: 'cost', weight: 0.15, unit: '%' }),
  ]),
  customer: Object.freeze([
    Object.freeze({ key: 'rating', label: 'Rating rata-rata', type: 'benefit', weight: 0.15, unit: 'bintang' }),
    Object.freeze({ key: 'completedOrders', label: 'Jumlah pesanan selesai', type: 'benefit', weight: 0.20, unit: 'pesanan' }),
    Object.freeze({ key: 'paidAmount', label: 'Total nilai transaksi lunas', type: 'benefit', weight: 0.25, unit: 'rupiah' }),
    Object.freeze({ key: 'orderFrequency', label: 'Frekuensi pemesanan', type: 'benefit', weight: 0.25, unit: 'pesanan' }),
    Object.freeze({ key: 'cancellationRate', label: 'Persentase pembatalan oleh Pelanggan', type: 'cost', weight: 0.15, unit: '%' }),
  ]),
});
