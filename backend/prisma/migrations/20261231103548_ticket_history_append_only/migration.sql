-- Lịch sử chỉ được ghi thêm, để ứng dụng không sửa hay xoá được dấu vết thao tác.
REVOKE UPDATE, DELETE ON "ticket_history" FROM kiosk_app;
