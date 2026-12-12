# Nhat ky loi Lab 5

## Loi trong rtl/mul16.sv (buoc 2)

- Smoke test (make sim): PASS: 206/206 phep nhan dung
- tb_mul16 (make sim TB_TOP=tb_mul16), dong LOI dau tien:LOI t=205000: ket qua thu 1 p=0x00000000, mong doi 0x0000008f
- Tren dang song: phep nhan nao, thoi diem, tin hieu nao khac voi dac ta: Phep nhan 1 (13 x 11, tu 35 ns den 205 ns): mplier dich dung tu 0x000b ve 0x0000 nhung acc giu nguyen 0x00000000 khong cong mcand du mplier[0] == 1.
- Vi sao smoke test khong thay: Smoke test giu nguyen a va b on dinh suot qua trinh tinh toan thay vi doi sang so rac sau khi bat tay, nen b[cnt] vo tinh khop voi bit cua mplier.
- Dong RTL sai va cach sua: Trong rtl/mul16.sv (nhanh CALC), sua dieu kien cong tu if (b[cnt]) thanh if (mplier[0]).

## 5 ban RTL cua giang vien

| Ban | Smoke test (make bug N=..) | tb_mul16 (make bug N=.. TB_TOP=tb_mul16) |
|-----|--------------------------------|------------------------------------------|
| 1   |          PASS                  |                  FAIL                    |
| 2   |          PASS                  |                  FAIL                    |
| 3   |          FAIL                  |                  FAIL                    |
| 4   |          FAIL                  |                  FAIL                    |
| 5   |          PASS                  |                  FAIL                    |

## Ban 1

- Dong LOI dau tien: `LOI t=1645000: ket qua thu 7 p=0x4a595b5f, mong doi 0x00000000` (va `LOI A2 t=2015000: mat resp_valid hoac doi p khi chua lay ket qua`)
- Kiem tra nao bat duoc (scoreboard / A1 / A2 / A3 / A4): scoreboard, A2 (chi bat duoc khi co backpressure `resp_ready = 0`)
- Tren dang song: thoi diem, tin hieu sai, gia tri: Tu t=1645000 va t=2015000, khi `resp_valid = 1` nhung ben nhan chua san sang (`resp_ready = 0`), mach khong giu nguyen `resp_valid` va `p` ma thoat khoi trang thai `DONE` / ghi de ket qua moi, lam lech hang doi ket qua.
- Gia thuyet (dong RTL nao sai, vi sao): O trang thai `DONE`, FSM khong cho dieu kien `if (resp_ready)` ma chuyen thang ve `IDLE` (hoac cho phep nhan yeu cau moi khi chua xong giao dich ket qua).
- Xac nhan: Khi chua co backpressure (`resp_ready = 1`), Ban 1 PASS 308/308; sau khi them backpressure ngau nhien va kiem tra A2, `make bug N=1 TB_TOP=tb_mul16` bao FAIL voi 301 loi.

## Ban 2

- Dong LOI dau tien: `LOI A1 t=925000: req_ready=1 va resp_valid=1 cung luc`
- Kiem tra nao bat duoc: A1, scoreboard
- Tren dang song: Tai t=925000 (va t=1125000), `req_ready` va `resp_valid` cung len muc 1 trong cung mot chu ky, dong thoi ket qua thu 5 bi sai (`p=0x6378083e`, mong doi `0x00010000`).
- Gia thuyet: Dieu kien xuat tin hieu `req_ready` bi gan sai (vi du `req_ready = (state != CALC)` thay vi `req_ready = (state == IDLE)`), khien mach bao san sang nhan yeu cau moi ngay khi dang o trang thai `DONE`.
- Xac nhan: Kiem tra giao thuc A1 bat duoc ngay vi pham `req_ready && resp_valid`, `make bug N=2 TB_TOP=tb_mul16` bao FAIL voi 309 loi.

## Ban 3

- Dong LOI dau tien: `LOI t=3145000: ket qua thu 18 p=0x00acf0a4, mong doi 0x0e6ef0a4`
- Kiem tra nao bat duoc: scoreboard
- Tren dang song: Tu t=3145000 tro di, cac phep nhan co tich lon hon 24 bit (nhu phep thu 18, 19, 20, 22) deu bi mat cac bit cao (`p=0x00acf0a4` thay vi `0x0e6ef0a4`, 8 bit cao luon bang `0x00`).
- Gia thuyet: Thanh ghi `mcand` hoac `acc` bi khai bao thieu do rong bit (khai bao 24 bit `[23:0]` thay vi 32 bit `[2*W-1:0]`), lam tran va mat du lieu khi dich trai qua bit 23.
- Xac nhan: Cac phep nhan nho (< 2^24) van dung, nhung cac phep nhan lon bi cat bit cao; `make bug N=3 TB_TOP=tb_mul16` bao FAIL voi 157 loi.

## Ban 4

- Dong LOI dau tien: `LOI t=1475000: ket qua thu 8 p=0x00008094, mong doi 0x00000000`
- Kiem tra nao bat duoc: scoreboard
- Tren dang song: Tai t=1475000, phep nhan thu 8 (`0 x 0xFFFF`, mong doi `0x00000000`) cho ra `p=0x00008094` (con du gia tri tich luy cu) va lam sai lech toan bo 307 phep nhan sau do.
- Gia thuyet: Thanh ghi `acc` khong duoc xoa ve `0` (`acc <= '0;`) khi bat dau nhan yeu cau moi tai trang thai `IDLE` (khi `req_valid && req_ready`), khien ket qua phep nhan moi bi cong don vao ket qua phep nhan truoc.
- Xac nhan: Chi phep nhan dau tien sau reset dung, toan bo 307 phep nhan tiep theo deu sai; `make bug N=4 TB_TOP=tb_mul16` bao FAIL voi 307 loi.

## Ban 5

- Dong LOI dau tien: `LOI A2 t=3865000: mat resp_valid hoac doi p khi chua lay ket qua` (va `LOI t=3865000: ket qua thu 21 p=0x00000000, mong doi 0x599f047b`)
- Kiem tra nao bat duoc: A2, scoreboard (chi bat duoc khi co backpressure `resp_ready = 0`)
- Tren dang song: Tai t=3865000 (va t=4775000), khi `resp_valid = 1` nhung `resp_ready = 0`, gia tri ngo ra `p` bi xoa ve `0x00000000` truoc khi ben nhan lay du lieu.
- Gia thuyet: Thanh ghi `acc` bi xoa ve `0` o trang thai `DONE` khi chua co `resp_ready` (hoac ngo ra `p` bi gan `resp_ready ? acc : '0`), lam mat du lieu trong luc cho ben nhan.
- Xac nhan: Khi `resp_ready = 1` lien tuc, Ban 5 PASS 308/308; sau khi them backpressure ngau nhien va kiem tra A2, `make bug N=5 TB_TOP=tb_mul16` bao FAIL voi 154 loi.
