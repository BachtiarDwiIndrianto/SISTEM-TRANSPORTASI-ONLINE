import { ManagerBackendFeaturePage } from '../components/ManagerBackendFeaturePage';

export function ManagerCompanyReportPage() {
  return <ManagerBackendFeaturePage eyebrow="MGR-007 · Laporan read-only" title="Laporan Perusahaan" description="Laporan perusahaan dibaca dari sumber backend yang berizin." gateId="TD-10 / TD-23 / TD-29" gateTitle="Data dan ekspor menunggu persetujuan" gateDescription="Backend belum menyediakan dataset atau izin ekspor yang disetujui." />;
}
