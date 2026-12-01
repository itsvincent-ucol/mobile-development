import '../../../model/ticket_enums.dart';
import 'device_asset_leaf.dart';
import 'location_group_node.dart';

class SchoolAssetTreeFactory {
  static LocationGroupNode createDefaultTree() {
    final room10A = LocationGroupNode(
      id: 'loc-10a',
      name: 'Ruang Kelas 10-A',
      levelLabel: 'Ruang Kelas',
      children: const [
        DeviceAssetLeaf(
          id: 'dev-prj-10a',
          name: 'Proyektor Epson EB-X500',
          assetCode: 'PRJ-10A-02',
          location: 'Ruang Kelas 10-A',
          category: DeviceCategory.projector,
        ),
        DeviceAssetLeaf(
          id: 'dev-aud-10a',
          name: 'Speaker Aktif Kelas 10-A',
          assetCode: 'AUD-10A-01',
          location: 'Ruang Kelas 10-A',
          category: DeviceCategory.audioSmartboard,
        ),
      ],
    );

    final roomGuru = LocationGroupNode(
      id: 'loc-rg',
      name: 'Ruang Guru Lt. 1',
      levelLabel: 'Kantor Guru',
      children: const [
        DeviceAssetLeaf(
          id: 'dev-prt-rg',
          name: 'Printer LaserJet Ruang Guru',
          assetCode: 'PRT-RG-04',
          location: 'Ruang Guru Lt. 1',
          category: DeviceCategory.printer,
        ),
      ],
    );

    final floor1 = LocationGroupNode(
      id: 'loc-fl1',
      name: 'Lantai 1 — Area Akademik & Guru',
      levelLabel: 'Lantai 1',
      children: [room10A, roomGuru],
    );

    final labKomputer = LocationGroupNode(
      id: 'loc-lab3',
      name: 'Lab Komputer Lt. 3',
      levelLabel: 'Laboratorium',
      children: const [
        DeviceAssetLeaf(
          id: 'dev-ap-lab3',
          name: 'Access Point Wi-Fi Lab 3',
          assetCode: 'AP-LAB3-01',
          location: 'Lab Komputer Lt. 3',
          category: DeviceCategory.networkWifi,
        ),
        DeviceAssetLeaf(
          id: 'dev-pc-lab3',
          name: 'PC Workstation Guru Lab 3',
          assetCode: 'PC-LAB3-01',
          location: 'Lab Komputer Lt. 3',
          category: DeviceCategory.computer,
        ),
      ],
    );

    final floor3 = LocationGroupNode(
      id: 'loc-fl3',
      name: 'Lantai 3 — Laboratorium ICT',
      levelLabel: 'Lantai 3',
      children: [labKomputer],
    );

    return LocationGroupNode(
      id: 'loc-campus',
      name: 'Infrastruktur ICT Sekolah',
      levelLabel: 'Kampus Utama',
      children: [floor1, floor3],
    );
  }
}
