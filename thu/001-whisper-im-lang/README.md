# 001. Cho AI chép lời nghe im lặng thì nó ghi gì?

- **Ngày thử:** 23/12/2026
- **Người hỏi:** Learning AI With Losers
- **Công cụ:** whisper.cpp 1.9.6, mô hình large-v3-turbo, bộ lọc giọng nói silero 5.1.2

## Cách thử
Bốn tệp dài 30 giây, không có tiếng người: im lặng, tiếng rè, tiếng ầm, tiếng ù 100 Hz. Mỗi tệp chép bằng tiếng Việt và tiếng Anh, với ba cách đặt. Tổng cộng 24 lần.

Đúng nghĩa là để trống, vì không ai nói gì.

## Kết quả
| Cách đặt | Tiếng Việt | Tiếng Anh |
|---|---|---|
| Mặc định | 4 trên 4 ra "Hãy subscribe cho kênh La La School Để không bỏ lỡ những video hấp dẫn" | 4 trên 4 ra "Thank you." |
| Tắt mốc giờ (`-nt`) | 3 lần gọi tên "Ghiền Mì Gõ", 1 lần "La La School" | 3 lần "Thank you.", 1 lần "you" |
| Bật bộ lọc giọng nói | 4 trên 4 để trống | 4 trên 4 để trống |

Lần thử ngày 23/12 chỉ có cách mặc định và bật bộ lọc. Ngày 26/12 chạy lại thì hai cách đó ra y như cũ. Cách tắt mốc giờ là phát hiện thêm lúc chạy lại: đổi một nút mà tên kênh trong câu bịa đổi ở 3 trên 4 lần tiếng Việt.

La La School và Ghiền Mì Gõ là tên do máy tự viết ra. Hai kênh này không liên quan tới lần thử.

Bản thô: `ket-qua.txt`.

## Chưa biết
Chỉ có bốn âm thanh, một mô hình, một phiên bản. Kết quả không nói lên mọi âm thanh hay mọi AI chép lời.

## Chạy lại
Cần `whisper-cli` và hai tệp mô hình tải từ [whisper.cpp](https://github.com/ggml-org/whisper.cpp).

```bash
MODEL=ggml-large-v3-turbo.bin VAD=ggml-silero-v5.1.2.bin ./run.sh
```

## Nguồn
- Whisper học từ 680.000 giờ âm thanh: https://arxiv.org/abs/2212.04356
- Whisper có thể bịa chữ khi gặp âm thanh không lời: https://arxiv.org/abs/2501.11378
- Trong mẫu của nghiên cứu này, 1,4% đoạn thu có câu bịa: https://arxiv.org/abs/2402.08021
- Người khác cũng gặp: https://github.com/m-bain/whisperX/issues/1086
