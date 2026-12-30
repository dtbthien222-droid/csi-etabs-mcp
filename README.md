# CSI ETABS & SAFE MCP Server (`csi-mcp` v2.3.0)

Máy chủ MCP (Model Context Protocol) hiệu năng cao viết bằng **.NET 10**, điều khiển trực tiếp **CSI ETABS v23** và **CSI SAFE v23** qua COM/OAPI (`ETABSv1.dll` / `SAFEv1.dll`).

## Điểm nổi bật & Tối ưu (v2.3.0)

- **43 MCP tools** qua stdio JSON-RPC (`protocolVersion: 2025-03-26`), khởi động **~149 ms**.
- **COM Resilience (`ComMessageFilter.cs`):** Triển khai `IOleMessageFilter` (`CoRegisterMessageFilter`), tự động retry khi ETABS/SAFE trả `SERVERCALL_RETRYLATER` (tối đa 15s, backoff 50ms) và retry `COMException` (`0x80010001` / `0x8001010A`).
- **Tối ưu Runtime .NET 10:** `TieredCompilation`, `TieredPGO`, Workstation GC (`ServerGarbageCollection=false`), `PublishReadyToRun`, buffer stdio 64KB, cache `CachedTools`.
- **Hỗ trợ tiêu chuẩn Việt Nam:** Preset vật liệu bê tông/thép TCVN và tổ hợp tải/tải gió **TCVN 2737:2023**.
- **Self-test tích hợp:** `--self-test-etabs`, `--self-test-safe`, `--self-test-all`.

## Yêu cầu hệ thống

- Windows 10/11 (x64)
- [.NET 10 Runtime / SDK](https://dotnet.microsoft.com/download/dotnet/10.0)
- **CSI ETABS v23** (`ETABSv1.dll`) và/hoặc **CSI SAFE v23** (`SAFEv1.dll`) đã cài đặt sẵn trên máy.

> **Lưu ý bản quyền:** Repository và Release **không phân phối lại** `ETABSv1.dll` / `SAFEv1.dll` của CSI. Bạn cần copy hai DLL này từ thư mục cài đặt ETABS/SAFE trên máy của bạn đặt cạnh `CsiMcp.exe` (hoặc cấu hình `<HintPath>` trong `CsiMcp.csproj` khi tự build).

## Tải nhanh (GitHub Releases `v2.3.0`)

1. Tải `CsiMcp-v2.3.0-win-x64.zip` tại mục **Releases (`v2.3.0`)** và giải nén vào một thư mục (ví dụ `C:\Tools\csi-mcp\publish\`).
2. Copy `ETABSv1.dll` (từ thư mục cài ETABS 23) và/hoặc `SAFEv1.dll` (từ thư mục cài SAFE 23) vào cùng thư mục với `CsiMcp.exe`.

## Tự biên dịch từ mã nguồn

```powershell
# Kiểm tra/chỉnh HintPath của ETABSv1.dll & SAFEv1.dll trong CsiMcp.csproj nếu cần
dotnet publish -c Release -r win-x64 --no-self-contained -o publish
```

## Cấu hình `mcp_config.json`

```json
{
  "mcpServers": {
    "csi-mcp": {
      "command": "C:\\Tools\\csi-mcp\\publish\\CsiMcp.exe",
      "env": {
        "DOTNET_CLI_TELEMETRY_OPTOUT": "1",
        "DOTNET_EnableDiagnostics": "0",
        "DOTNET_gcServer": "0"
      }
    }
  }
}
```

## Cấu trúc mã nguồn

- `CsiMcp.csproj` — cấu hình build .NET 10 (`win-x64`, `TieredPGO`, Workstation GC)
- `Program.cs` — vòng lặp stdio JSON-RPC & đăng ký 43 MCP tools
- `ComMessageFilter.cs` — bộ lọc `IOleMessageFilter` chống lỗi bận COM
- `CsiClient.cs` — kết nối, mô hình hóa, tải trọng, phân tích & thiết kế cốt lõi
- `CsiClient.Extended.cs` — công cụ mở rộng (diaphragm, spring, pier/spandrel, TCVN wind, audit)
- `CsiClient.V2.cs` — tính năng v2 (tendon, design strips, capture window, batch)
- `tests/test_v2_integration.py` — kiểm thử tích hợp ETABS/SAFE v2
- `sync-csi-mcp.ps1` — script đồng bộ mã nguồn sạch từ `C:\Tools\csi-mcp`

## Các kho liên quan

- **Bộ các MCP đang hoạt động / đã tối ưu:** https://github.com/dtbthien222-droid/my-mcp-suite
