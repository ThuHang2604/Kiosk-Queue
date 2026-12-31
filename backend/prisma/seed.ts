import { PrismaPg } from '@prisma/adapter-pg';
import { hash } from 'argon2';
import config from '../prisma.config.js';
import { PrismaClient, type Prisma } from '../src/generated/prisma/client.js';

interface RoomSeed {
  code: string;
  name: string;
  kind: string;
  // Đường đi từ cấp cao nhất, ví dụ ['Tòa A', 'Tầng 1']. Trống nếu cơ sở chỉ có phòng.
  path: string[];
  services: string[];
}

interface FacilitySeed {
  code: string;
  name: string;
  processingAutoMin: number | null;
  absentAutoMin: number | null;
  services: { name: string; isActive?: boolean }[];
  rooms: RoomSeed[];
  // Nơi đặt kiosk là đường đi đầy đủ đến vị trí.
  kiosks: { code: string; name: string; path: string[]; isActive?: boolean }[];
  displays: { code: string; name: string; rooms: string[]; isActive?: boolean }[];
  accounts: {
    username: string;
    fullName: string;
    isStaff: boolean;
    isManager: boolean;
    rooms: string[];
  }[];
}

const LEGAL_BASIS = 'Điều 3 Luật Khám bệnh, chữa bệnh 2023';

const mandatoryGroups = [
  { code: 'MP-001', name: 'Cấp cứu', level: 1, conditionText: 'Tình trạng cấp cứu, do nhân viên y tế đánh giá' },
  { code: 'MP-002', name: 'Trẻ em', level: 2, conditionText: 'Dưới 6 tuổi' },
  { code: 'MP-003', name: 'Phụ nữ có thai', level: 2, conditionText: 'Đã xác minh đang mang thai' },
  { code: 'MP-004', name: 'Người cao tuổi', level: 2, conditionText: 'Từ đủ 75 tuổi' },
  { code: 'MP-005', name: 'Người khuyết tật', level: 2, conditionText: 'Khuyết tật đặc biệt nặng hoặc nặng' },
  { code: 'MP-006', name: 'Người có công', level: 2, conditionText: 'Người có công với cách mạng' },
];

const facilities: FacilitySeed[] = [
  {
    code: 'bv-abc',
    name: 'Bệnh viện ABC',
    processingAutoMin: 30,
    absentAutoMin: 60,
    services: [
      { name: 'Tiếp nhận / Tư vấn' },
      { name: 'Khám nội' },
      { name: 'Khám nhi' },
      { name: 'Xét nghiệm' },
      { name: 'X-quang' },
      { name: 'Siêu âm' },
      { name: 'Đo điện tim', isActive: false },
    ],
    rooms: [
      { code: 'Q1', name: 'Quầy 1', kind: 'Quầy', path: ['Tòa A', 'Tầng 1'], services: ['Tiếp nhận / Tư vấn'] },
      { code: 'XN1', name: 'Xét nghiệm 1', kind: 'Phòng', path: ['Tòa A', 'Tầng 1'], services: ['Xét nghiệm'] },
      { code: 'P201', name: 'Phòng 201', kind: 'Phòng', path: ['Tòa A', 'Tầng 2'], services: ['Khám nội', 'Siêu âm'] },
      { code: 'P202', name: 'Phòng 202', kind: 'Phòng', path: ['Tòa A', 'Tầng 2'], services: ['Khám nội'] },
      { code: 'B101', name: 'Phòng B101', kind: 'Phòng', path: ['Tòa B', 'Tầng 1'], services: ['Khám nhi'] },
      { code: 'XQ1', name: 'X-quang 1', kind: 'Phòng', path: ['Tòa B', 'Tầng 1'], services: ['X-quang'] },
    ],
    kiosks: [
      { code: 'K01', name: 'Kiosk sảnh A', path: ['Tòa A', 'Tầng 1'] },
      { code: 'K02', name: 'Kiosk Tầng 2', path: ['Tòa A', 'Tầng 2'] },
      { code: 'K03', name: 'Kiosk sảnh B', path: ['Tòa B', 'Tầng 1'] },
      { code: 'K04', name: 'Kiosk dự phòng', path: ['Tòa A', 'Tầng 1'], isActive: false },
    ],
    displays: [
      { code: 'MH01', name: 'Màn hình Tầng 2, Tòa A', rooms: ['P201', 'P202'] },
      { code: 'MH02', name: 'Màn hình Tầng 1, Tòa B', rooms: ['B101', 'XQ1'] },
      { code: 'MH03', name: 'Màn hình dự phòng', rooms: ['P202'], isActive: false },
    ],
    accounts: [
      { username: 'nv.abc', fullName: 'Nguyễn Văn Mẫu', isStaff: true, isManager: false, rooms: ['Q1', 'XN1', 'B101', 'XQ1'] },
      { username: 'ql.abc', fullName: 'Trần Thị Mẫu', isStaff: false, isManager: true, rooms: [] },
      { username: 'nvql.abc', fullName: 'Lê Văn Mẫu', isStaff: true, isManager: true, rooms: ['P201', 'P202', 'XN1'] },
    ],
  },
  {
    code: 'pk-cdf',
    name: 'Phòng khám CDF',
    processingAutoMin: null,
    absentAutoMin: null,
    services: [{ name: 'Tiếp nhận / Tư vấn' }, { name: 'Khám tổng quát' }, { name: 'Xét nghiệm' }],
    rooms: [
      { code: 'P1', name: 'Phòng 1', kind: 'Phòng', path: [], services: ['Tiếp nhận / Tư vấn', 'Khám tổng quát'] },
      { code: 'P2', name: 'Phòng 2', kind: 'Phòng', path: [], services: ['Khám tổng quát'] },
      { code: 'P3', name: 'Phòng 3', kind: 'Phòng', path: [], services: ['Xét nghiệm'] },
    ],
    kiosks: [{ code: 'K01', name: 'Kiosk Phòng 1', path: ['Phòng 1'] }],
    displays: [{ code: 'MH01', name: 'Màn hình chờ chung', rooms: ['P1', 'P2', 'P3'] }],
    accounts: [
      { username: 'nv.cdf', fullName: 'Phạm Văn Thử', isStaff: true, isManager: false, rooms: ['P1', 'P2'] },
      { username: 'ql.cdf', fullName: 'Hoàng Thị Thử', isStaff: false, isManager: true, rooms: [] },
      { username: 'nvql.cdf', fullName: 'Vũ Văn Thử', isStaff: true, isManager: true, rooms: ['P2', 'P3'] },
    ],
  },
];

function getId(ids: Map<string, number>, key: string): number {
  const id = ids.get(key);
  if (id === undefined) {
    throw new Error(`Dữ liệu mẫu tham chiếu mục không tồn tại: ${key}`);
  }
  return id;
}

async function seedStatuses(tx: Prisma.TransactionClient, facilityId: number, seed: FacilitySeed) {
  const add = (data: Omit<Prisma.StatusUncheckedCreateInput, 'facilityId'>) =>
    tx.status.create({ data: { ...data, facilityId } });

  const waiting = await add({ name: 'Đợi', statusGroup: 'WAITING', builtinCode: 'DOI' });
  const calling = await add({ name: 'Gọi', statusGroup: 'CALLING', builtinCode: 'GOI' });
  const processing = await add({ name: 'Xử lý', statusGroup: 'PROCESSING', builtinCode: 'XU_LY' });
  const finished = await add({ name: 'Kết thúc', statusGroup: 'CLOSED', builtinCode: 'KET_THUC' });
  const expired = await add({ name: 'Hết hạn', statusGroup: 'CLOSED', builtinCode: 'HET_HAN' });
  const absent = await add({ name: 'Vắng', statusGroup: 'PAUSED' });

  const rules: Prisma.TransitionRuleCreateManyInput[] = [
    { fromStatusId: waiting.id, toStatusId: calling.id, staffCanClick: true },
    { fromStatusId: calling.id, toStatusId: processing.id, staffCanClick: true },
    { fromStatusId: calling.id, toStatusId: expired.id, staffCanClick: true },
    { fromStatusId: calling.id, toStatusId: absent.id, staffCanClick: true },
    { fromStatusId: processing.id, toStatusId: finished.id, staffCanClick: true, autoAfterMin: seed.processingAutoMin },
    { fromStatusId: absent.id, toStatusId: processing.id, staffCanClick: true },
  ];
  // Không có số phút thì Vắng chỉ thành Hết hạn ở tác vụ cuối ngày, không cần quy tắc.
  if (seed.absentAutoMin !== null) {
    rules.push({ fromStatusId: absent.id, toStatusId: expired.id, autoAfterMin: seed.absentAutoMin });
  }
  await tx.transitionRule.createMany({ data: rules });
}

async function seedFacility(tx: Prisma.TransactionClient, seed: FacilitySeed, password: string) {
  const facility = await tx.facility.create({
    data: { code: seed.code, name: seed.name, dayEndTime: new Date('1970-01-01T23:00:00Z') },
  });
  const facilityId = facility.id;

  await seedStatuses(tx, facilityId, seed);

  const serviceIds = new Map<string, number>();
  for (const service of seed.services) {
    const created = await tx.service.create({ data: { ...service, facilityId } });
    serviceIds.set(service.name, created.id);
  }

  const locationIds = new Map<string, number>();
  const roomIds = new Map<string, number>();
  for (const room of seed.rooms) {
    let parentId: number | null = null;
    for (const [depth, name] of room.path.entries()) {
      const key = room.path.slice(0, depth + 1).join('/');
      let id = locationIds.get(key);
      if (id === undefined) {
        const created: { id: number } = await tx.location.create({
          data: { facilityId, parentId, name, kind: depth === 0 ? 'Tòa' : 'Tầng' },
        });
        id = created.id;
        locationIds.set(key, id);
      }
      parentId = id;
    }
    const created = await tx.location.create({
      data: {
        facilityId,
        parentId,
        name: room.name,
        kind: room.kind,
        isServicePoint: true,
        pointCode: room.code,
        services: { create: room.services.map((name) => ({ serviceId: getId(serviceIds, name) })) },
      },
    });
    locationIds.set([...room.path, room.name].join('/'), created.id);
    roomIds.set(room.code, created.id);
  }

  for (const { path, ...kiosk } of seed.kiosks) {
    await tx.kiosk.create({
      data: { ...kiosk, facilityId, locationId: getId(locationIds, path.join('/')) },
    });
  }

  for (const { rooms, ...display } of seed.displays) {
    await tx.display.create({
      data: {
        ...display,
        facilityId,
        locations: { create: rooms.map((code) => ({ locationId: getId(roomIds, code) })) },
      },
    });
  }

  for (const { rooms, ...account } of seed.accounts) {
    await tx.userAccount.create({
      data: {
        ...account,
        facilityId,
        passwordHash: await hash(password),
        assignments: { create: rooms.map((code) => ({ locationId: getId(roomIds, code) })) },
      },
    });
  }
}

const password = process.env.SEED_PASSWORD;
if (!password) {
  throw new Error('Thiếu biến môi trường SEED_PASSWORD');
}
const connectionString = config.datasource?.url;
if (!connectionString) {
  throw new Error('Thiếu biến môi trường MIGRATION_DB_PASSWORD');
}

const db = new PrismaClient({ adapter: new PrismaPg({ connectionString }) });
try {
  await db.$transaction(async (tx) => {
    for (const group of mandatoryGroups) {
      const existing = await tx.priorityGroup.findFirst({ where: { facilityId: null, code: group.code } });
      if (!existing) {
        await tx.priorityGroup.create({ data: { ...group, legalBasis: LEGAL_BASIS } });
      }
    }
  });

  for (const seed of facilities) {
    // Cơ sở đã có thì bỏ qua, để không ghi đè cấu hình đã sửa.
    if (await db.facility.findUnique({ where: { code: seed.code } })) {
      console.info(`Bỏ qua ${seed.name}: đã có dữ liệu`);
      continue;
    }
    await db.$transaction((tx) => seedFacility(tx, seed, password), { timeout: 30_000 });
    console.info(`Đã tạo ${seed.name}`);
  }
} finally {
  await db.$disconnect();
}
