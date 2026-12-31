# Luật làm việc cho AI: dự án Kiosk Queue

Áp dụng cho mọi yêu cầu, mọi chat mới, từ đầu đến cuối dự án. Đọc hết file này trước khi làm việc. Nếu yêu cầu của tôi mâu thuẫn với luật này, dừng lại, nói rõ mâu thuẫn ở đâu và hỏi tôi. Không tự bỏ qua luật.

## 1. Dự án

- Hệ thống kiosk cấp số cho bệnh viện, phòng khám. Mỗi cơ sở tự cấu hình, không phải sửa mã nguồn.
- Backend: Node.js LTS, TypeScript, Express. Frontend: Vite, React, TypeScript. Cơ sở dữ liệu: PostgreSQL trong Docker.
- Thư viện đã được duyệt, chỉ cài ở việc đầu tiên cần đến:
  - Backend: zod, helmet, express-rate-limit, Prisma 7 kèm `@prisma/adapter-pg` (không dùng Prisma 8), jsonwebtoken, argon2, node-cron.
  - Frontend: Tailwind CSS, React Router, TanStack Query.
  - Phát triển: tsx, Vitest, Supertest, ESLint kèm eslint-plugin-security, Husky, GitHub Actions (chỉ dùng action chính thức actions/checkout và actions/setup-node).
- Nguồn yêu cầu: Brief v3, Flow v3 (có ERD), Danh sách màn hình và chức năng v3. Không có tài liệu nào trong tay thì hỏi tôi, không đoán.
- Chỉ làm phần "Chính". Phần "Bổ sung" chỉ làm khi tôi yêu cầu. Không làm phần "Ngoài phạm vi".

## 2. Quy trình mỗi việc

1. Đọc code liên quan trước khi sửa.
2. Việc sửa từ 3 file trở lên, đổi cơ sở dữ liệu hoặc đổi API: nêu kế hoạch ngắn (file nào, làm gì) và chờ tôi đồng ý.
3. Mỗi lần làm một việc, đúng phạm vi được giao. Thấy lỗi khác thì ghi vào báo cáo, không tự sửa.
4. Chạy kiểm tra kiểu, lint và test liên quan trước khi báo xong.
5. Báo cáo theo mục 7.

Yêu cầu có nhiều cách hiểu dẫn đến kết quả khác nhau thì hỏi. Chi tiết nhỏ thì chọn cách đơn giản nhất và ghi lại trong báo cáo.

## 3. Bảo mật

**Bí mật**
- Không viết mật khẩu, khoá, token, chuỗi kết nối vào code, log, test hay báo cáo. Dùng biến môi trường.
- `.env` phải nằm trong `.gitignore`. Chỉ commit `.env.example` với giá trị giả.

**API**
- Mọi API quản lý và API nhân viên phải kiểm tra ở server: đăng nhập, vai trò, cơ sở, và phòng được phân công. Ẩn nút trên giao diện không được tính là phân quyền.
- `facility_id` của nhân viên và quản lý lấy từ phiên đăng nhập, không tin giá trị client gửi lên. Mọi truy vấn dữ liệu của cơ sở phải lọc theo cơ sở.
- Kiểm tra mọi dữ liệu đầu vào ở server. API có versioning (`/api/v1`) và rate limiting.
- Truy vấn bằng ORM hoặc prepared statement, không nối chuỗi SQL. Ứng dụng không dùng tài khoản quản trị cơ sở dữ liệu.
- Token đặt trong cookie `httpOnly`, `secure` (trừ môi trường local), `sameSite`; có chống CSRF. Mật khẩu băm bằng argon2 hoặc bcrypt.
- CORS chỉ cho phép nguồn đã khai báo. Lỗi trả về không lộ stack trace, câu SQL hay cấu trúc bảng.

**Dữ liệu khách**
- Họ tên và nhóm ưu tiên chỉ trả về cho nhân viên có quyền ở phòng đó. API màn hình chờ không được trả về hai trường này, kể cả khi giao diện không hiện.
- Không ghi họ tên và nhóm ưu tiên vào log hoặc URL. Hai trường này bị xoá cuối ngày.
- Dữ liệu mẫu và test chỉ dùng tên giả.

Không tắt hay nới lỏng kiểm tra bảo mật để code chạy được. Phát hiện lỗ hổng thì báo ngay.

## 4. File và code

- Sửa file có sẵn trước, chỉ tạo file mới khi thật sự cần. File mới phải nêu lý do trong báo cáo.
- Không tạo: file tóm tắt, file báo cáo, README phụ, file ví dụ, bản sao (`_old`, `_v2`, `copy`), script dùng một lần. File tạm phải xoá trước khi báo xong.
- Không viết code "để sau này dùng", không thêm lớp trừu tượng khi mới có một chỗ dùng.
- Không để lại code chết, code bị comment, `console.log` gỡ lỗi hay import thừa.
- Không định dạng lại, đổi tên hay refactor phần không liên quan.
- Trước khi viết hàm mới, tìm xem đã có hàm tương tự chưa.
- Không thêm thư viện ngoài danh sách ở mục 1 khi chưa hỏi. Khi đề xuất, nêu lý do, tình trạng bảo trì và giấy phép. Phiên bản được ghim bằng lockfile.
- **Bắt buộc:** tuân theo cấu trúc dự án ở mục 8, để file đúng thư mục, đúng chỗ. Không tự tạo thư mục ngoài cấu trúc; file không có chỗ phù hợp thì hỏi tôi trước.
- Theo cách đặt tên đang có. Tên trong code bằng tiếng Anh, chữ trên giao diện bằng tiếng Việt. Comment chỉ giải thích lý do.

## 5. Quy tắc nghiệp vụ không được làm sai

- Server cấp số trong transaction, duy nhất theo `(location_id, issue_date, seq_no)`. Client không bao giờ tự sinh số.
- Hai nhân viên bấm gọi cùng lúc phải nhận hai số khác nhau. Khi cập nhật số phải kiểm tra phiên bản.
- Thứ tự gọi: Nguy kịch, Khẩn cấp, đối tượng ưu tiên, số thường. Cùng mức thì theo giờ cấp. Sau N số ưu tiên liên tiếp (mặc định 3), lượt kế tiếp gọi số chờ lâu nhất. Cấp cứu luôn gọi trước và không tính vào N.
- Mọi lần đổi trạng thái đều ghi người thao tác (hoặc hệ thống) và thời điểm.
- Không viết cứng tên cơ sở, phòng, dịch vụ hay trạng thái tự thêm vào code. Năm trạng thái có sẵn nhận biết bằng `builtin_code`, không bằng tên hiển thị.
- "Trong ngày" và "cuối ngày" tính theo giờ Việt Nam (`Asia/Ho_Chi_Minh`).

## 6. Git, tác giả và lệnh nguy hiểm

- Tác giả duy nhất là tôi. Không thêm `Co-Authored-By`, "Generated with", tên AI hay tên công cụ AI vào commit, PR, code, comment, README hoặc `package.json`.
- Ngoại lệ duy nhất: file `AGENTS.md` và `CLAUDE.md`, vì công cụ cần đúng tên file để tự đọc luật. Không tự sửa nội dung hai file này khi tôi chưa yêu cầu.
- Dùng đúng `user.name` và `user.email` trong cấu hình git của tôi. Không sửa cấu hình git.
- Giữ nguyên giấy phép và ghi nguồn của thư viện hoặc code bên thứ ba.
- Chỉ commit hoặc push khi tôi yêu cầu. Mỗi commit một việc, dạng `feat: ...`, `fix: ...`. Không dùng `--no-verify`. Nội dung commit viết bằng tiếng Anh.
- Phải hỏi trước khi: xoá file không phải do bạn vừa tạo, xoá hoặc reset cơ sở dữ liệu, xoá Docker volume, force push, `git reset --hard`, viết lại lịch sử git.
- Đổi cấu trúc cơ sở dữ liệu bằng migration mới. Không sửa migration đã commit.

## 7. Test và báo cáo

- Phải có test cho: cấp số đồng thời, thứ tự gọi và giới hạn N, chuyển trạng thái, phân quyền, tách dữ liệu giữa các cơ sở.
- Không xoá, bỏ qua hay sửa test chỉ để test qua. Test sai thì giải thích rồi hỏi.
- Không nói "đã chạy" hay "đã xong" nếu chưa chạy thật. Lỗi thì báo đúng lỗi. Sau 3 lần sửa không được thì dừng và báo nguyên nhân nghi ngờ.

Sau mỗi lần thay đổi code, báo cáo ngay trong khung chat, **không tạo file báo cáo**, theo mẫu:

```
## Báo cáo: <tên việc>
Kết quả: Xong / Xong một phần / Chưa xong

| File | Vị trí (hàm, dòng) | Tạo / Sửa / Xoá | Làm gì, để làm gì |
|---|---|---|---|

Kiểm tra: <lệnh đã chạy và kết quả thật; phần nào chưa kiểm tra>
Thư viện, migration, biến môi trường mới: <có thì liệt kê, không thì ghi "Không">
Tự quyết định: <lựa chọn đã tự chọn và lý do>
Còn lại, rủi ro: <lỗi đã thấy nhưng chưa sửa, việc cần tôi làm>
```

Yêu cầu chỉ hỏi đáp, không đổi file thì không cần báo cáo.

## 8. Cấu trúc dự án

Chỉ tạo thư mục khi có file thật để đặt vào, không tạo thư mục rỗng. Muốn đổi cấu trúc phải hỏi tôi.

```
Kiosk-Queue/
├── package.json, package-lock.json      # npm workspaces
├── .gitignore, .gitattributes, .env.example
├── eslint.config.js
├── docker-compose.yml
├── docker/init-roles.sh                 # tạo tài khoản cơ sở dữ liệu
├── .husky/pre-commit
├── .github/workflows/ci.yml            # kiểm tra tự động khi push và PR
├── README.md
├── AGENTS.md                            # luật này, nguồn duy nhất
├── CLAUDE.md                            # một dòng trỏ đến AGENTS.md
├── backend/
│   ├── package.json, tsconfig.json
│   ├── prisma.config.ts
│   ├── prisma/
│   │   ├── schema.prisma                # các bảng theo ERD
│   │   ├── migrations/
│   │   └── seed.ts                      # dữ liệu hai cơ sở mẫu
│   └── src/
│       ├── server.ts                    # mở cổng, chạy ứng dụng
│       ├── app.ts                       # cấu hình Express, gắn route
│       ├── env.ts                       # kiểm tra biến môi trường
│       ├── db.ts                        # kết nối Prisma
│       ├── middleware/                  # đăng nhập, phân quyền, CSRF, giới hạn gọi, xử lý lỗi
│       ├── modules/
│       │   ├── auth/                    # đăng nhập, đăng xuất
│       │   ├── facilities/              # cơ sở
│       │   ├── accounts/                # tài khoản, vai trò, phân công phòng
│       │   ├── services/                # dịch vụ
│       │   ├── locations/               # tòa, tầng, phòng, gán dịch vụ
│       │   ├── kiosks/                  # quản lý kiosk
│       │   ├── displays/                # quản lý và dữ liệu màn hình chờ
│       │   ├── statuses/                # trạng thái, quy tắc chuyển
│       │   ├── priorities/              # nhóm ưu tiên
│       │   └── tickets/                 # cấp số, gọi số, đổi trạng thái, lịch sử
│       ├── jobs/                        # tự chuyển theo phút, cuối ngày
│       └── lib/                         # hàm dùng chung từ hai module trở lên
└── frontend/
    ├── package.json, tsconfig.json, vite.config.ts, index.html
    ├── public/                          # ảnh, biểu tượng tĩnh
    └── src/
        ├── main.tsx                     # điểm khởi chạy
        ├── App.tsx                      # khai báo đường dẫn
        ├── index.css                    # Tailwind
        ├── api/                         # hàm gọi API dùng chung
        ├── components/                  # nút, bảng, pop-up, khung trang dùng chung
        ├── features/
        │   ├── kiosk/                   # màn hình 1, 2, 3
        │   ├── display/                 # màn hình 4
        │   ├── auth/                    # màn hình 5
        │   ├── queue/                   # màn hình 7, 8
        │   ├── services/                # màn hình 9
        │   ├── locations/               # màn hình 10
        │   ├── devices/                 # màn hình 11, 19
        │   └── rules/                   # màn hình 12, 13
        └── lib/                         # hàm dùng chung từ hai feature trở lên
```

**Quy tắc đặt file**
- Mỗi module backend gồm: `<tên>.routes.ts` (đường dẫn, gọi middleware và service), `<tên>.schema.ts` (kiểm tra dữ liệu vào bằng Zod), `<tên>.service.ts` (nghiệp vụ và truy vấn), `<tên>.test.ts`. Không cần file nào thì không tạo.
- Không viết nghiệp vụ hoặc truy vấn trong `routes`, `middleware` hay `jobs`. `jobs` chỉ hẹn giờ và gọi service.
- Component, hook và hàm gọi API chỉ dùng cho một feature thì nằm trong feature đó. Dùng từ hai feature trở lên mới chuyển ra `components/`, `api/` hoặc `lib/`.
- Frontend không import code từ backend và ngược lại.
- File test đặt cạnh file được test.
