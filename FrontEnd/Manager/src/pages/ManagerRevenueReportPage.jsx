import { ManagerBackendFeaturePage } from '../components/ManagerBackendFeaturePage';

export function ManagerRevenueReportPage() {
  return <ManagerBackendFeaturePage eyebrow="MGR-006 · Laporan read-only" title="Laporan Pendapatan" description="Angka pendapatan hanya berasal dari laporan finansial backend." gateId="TD-14 / TD-15 / TD-23" gateTitle="Laporan finansial ditahan backend" gateDescription="Backend belum mengirim nominal sebelum aturan pelunasan, komisi, dan definisi laporan disetujui." />;
}
