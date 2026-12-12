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
| 1   |          PASS                  |                                          |
| 2   |          PASS                  |                                          |
| 3   |          FAIL                  |                                          |
| 4   |          FAIL                  |                                          |
| 5   |          PASS                  |                                          |

## Ban 1

- Dong LOI dau tien:
- Kiem tra nao bat duoc (scoreboard / A1 / A2 / A3 / A4):
- Tren dang song: thoi diem, tin hieu sai, gia tri:
- Gia thuyet (dong RTL nao sai, vi sao):
- Xac nhan:

## Ban 2

- Dong LOI dau tien:
- Kiem tra nao bat duoc:
- Tren dang song:
- Gia thuyet:
- Xac nhan:

## Ban 3

- Dong LOI dau tien:
- Kiem tra nao bat duoc:
- Tren dang song:
- Gia thuyet:
- Xac nhan:

## Ban 4

- Dong LOI dau tien:
- Kiem tra nao bat duoc:
- Tren dang song:
- Gia thuyet:
- Xac nhan:

## Ban 5

- Dong LOI dau tien:
- Kiem tra nao bat duoc:
- Tren dang song:
- Gia thuyet:
- Xac nhan:
