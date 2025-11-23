# Giám sát vCenter với Prometheus & Grafana

Stack này gom một exporter VMware, Prometheus, Alertmanager và Grafana vào cùng một `docker compose` để thu thập và trực quan hóa số liệu từ vCenter/ESXi.

## Thành phần chính

- **vmware-exporter**: `pryorda/vmware_exporter` lấy metric từ vCenter thông qua API.
- **Prometheus**: lưu trữ metric và áp dụng các rule cảnh báo trong `prometheus/alerts.yml`.
- **Alertmanager**: định tuyến cảnh báo Prometheus sang các kênh như Telegram.
- **Grafana**: hiển thị dashboard và tạo cảnh báo thống nhất (Unified Alerting).

Tất cả dịch vụ dùng phiên bản cụ thể (không phải `latest`) để tránh thay đổi bất ngờ.

## Chuẩn bị

1. **Docker & Docker Compose plugin** trên máy host.
2. **Tạo file `.env`** từ mẫu:
   ```bash
   cp .env.example .env
   ```
   Điền thông tin vSphere (`VSPHERE_*`), tài khoản Grafana và thông tin Telegram (nếu dùng alert).
3. **Tạo contact point Grafana**:
   ```bash
   cp grafana/provisioning/alerting/contact-points.example.yml \
      grafana/provisioning/alerting/contact-points.yml
   ```
   Thay `<TELEGRAM_BOT_TOKEN>` và `<TELEGRAM_CHAT_ID>` bằng giá trị thực tế. File này đã nằm trong `.gitignore`.

> ⚠️ Tuyệt đối không commit `.env` hoặc các file chứa mật khẩu/bot token.

## Khởi chạy nhanh

```bash
docker compose pull
docker compose up -d
```

Hoặc chạy script:

```bash
./setup-script.sh
```

Script sẽ kiểm tra các file cấu hình cần thiết, kéo image và khởi động stack.

## Truy cập

- Grafana: http://localhost:3000 (dùng user/password trong `.env`)
- Prometheus: http://localhost:9090
- Alertmanager: http://localhost:9093
- VMware Exporter: http://localhost:9272/metrics

## Thư mục & cấu hình quan trọng

| Đường dẫn | Nội dung |
| --- | --- |
| `grafana/provisioning/datasources/datasource.yml` | Datasource Prometheus |
| `grafana/provisioning/dashboards/` | Tất cả dashboard JSON được provisioning tự động |
| `prometheus/prometheus.yml` | Cấu hình scrape target/exporter |
| `prometheus/alerts.yml` | Rule cảnh báo Prometheus |
| `alertmanager/alertmanager.yml` | Route cảnh báo và receiver |

Dashboard JSON có thể chỉnh sửa trực tiếp rồi chạy `docker compose up -d grafana` để Grafana nạp lại.

## Alerting

- Prometheus → Alertmanager: cấu hình trong `prometheus/alerts.yml`.
- Grafana Unified Alerting: file provisioning trong `grafana/provisioning/alerting/`.
- Telegram contact point phải dùng token hợp lệ, nếu không Grafana sẽ log lỗi HTTP 404 khi gửi cảnh báo.

## Bảo mật & vận hành

- Luôn xoay vòng mật khẩu/token sau khi lộ.
- Nếu triển khai ngoài localhost, cân nhắc reverse proxy + TLS, giới hạn cổng `9090/9093/3000/9272`.
- Backup volume Docker (`grafana_data`, `prometheus_data`, `alertmanager_data`) trước khi nâng cấp.

## Gỡ lỗi nhanh

```bash
docker compose ps
docker compose logs <service> --tail=200
```

Một số lỗi thường gặp:

- **Không có metric**: kiểm tra `vmware-exporter` logs xem kết nối vCenter có thành công.
- **Dashboard trống**: đảm bảo `grafana/provisioning/dashboards/dashboard.yml` tồn tại và không bị che bởi bind mount khác.
- **Alert Grafana lỗi biểu thức**: sửa rule tương ứng trong UI hoặc file provisioning rồi khởi động lại Grafana.

Chúc bạn giám sát hệ thống vui vẻ!
