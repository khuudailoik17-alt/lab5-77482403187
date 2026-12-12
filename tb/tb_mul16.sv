`timescale 1ns/1ps
// =============================================================
// Testbench Lab 5 cho mul16 - KHUNG. Sinh vien viet cac phan TODO
// theo tung buoc cua tai lieu Lab 5. Chay: make sim TB_TOP=tb_mul16
// =============================================================
module tb_mul16;
    localparam int W    = 16;
    localparam int N    = 300;   // so phep nhan ngau nhien
    localparam int MAXQ = 16;    // so o cua hang doi ket qua mong doi

    logic           clk = 0;
    logic           rst;
    logic           req_valid, req_ready;
    logic [W-1:0]   a, b;
    logic           resp_valid, resp_ready;
    logic [2*W-1:0] p;

    int          errors = 0;
    int          n_gui  = 0;     // so yeu cau da duoc nhan (driver dem)
    int          n_nhan = 0;     // so ket qua da nhan (scoreboard dem)
    int unsigned r;

    mul16 #(.W(W)) dut (
        .clk(clk), .rst(rst),
        .req_valid(req_valid), .req_ready(req_ready), .a(a), .b(b),
        .resp_valid(resp_valid), .resp_ready(resp_ready), .p(p)
    );

    always #5 clk = ~clk;   // chu ky 10 ns

    // ---------- Driver ----------
    // Dat a, b, req_valid = 1 roi giu nguyen den canh len co req_ready = 1.
    task automatic gui(input logic [W-1:0] x, input logic [W-1:0] y);
	    a = x;
b = y;
req_valid = 1'b1;
@(posedge clk);
while (!req_ready) @(posedge clk);
#1;
req_valid = 1'b0;
r = $urandom;
a = r[15:0];
b = r[31:16];
n_gui = n_gui + 1;
    endtask

    task automatic nghi(input int k);
        repeat (k) @(posedge clk);
        if (k > 0) #1;
    endtask

// ---------- Backpressure ----------
    int unsigned r_bp;
    always @(posedge clk) begin
        #1;
        if (rst) begin
            resp_ready = 1'b1;
        end else begin
            r_bp = $urandom;
            resp_ready = (r_bp[1:0] != 2'b00); // 75% san sang, 25% ban (resp_ready = 0)
        end
    end
    // ---------- Scoreboard, kiem tra giao thuc, do phu ----------
    logic [2*W-1:0] exp_q [0:MAXQ-1];   // hang doi vong: ket qua mong doi
    int             wr = 0, rd = 0;     // vi tri ghi, vi tri doc
logic           prev_resp_valid, prev_resp_ready;
logic [2*W-1:0] prev_p;
logic           prev_req_valid, prev_req_ready;
logic [W-1:0]   prev_a, prev_b;
int cov_backpressure = 0;
int cov_stall_req    = 0;
int cov_zero_op      = 0;
int cov_max_op       = 0;
int cov_back2back    = 0;
always @(posedge clk) begin
        if (rst) begin
		// --- Do do phu (Buoc 5) ---
if (resp_valid && !resp_ready) cov_backpressure = cov_backpressure + 1;
if (req_valid && !req_ready)   cov_stall_req    = cov_stall_req + 1;
if (req_valid && req_ready) begin
    if (a == '0 || b == '0)    cov_zero_op      = cov_zero_op + 1;
    if (a == '1 || b == '1)    cov_max_op       = cov_max_op + 1;
    if (prev_resp_valid && prev_resp_ready) cov_back2back = cov_back2back + 1;
end
            prev_resp_valid <= 1'b0;
            prev_resp_ready <= 1'b0;
            prev_req_valid  <= 1'b0;
            prev_req_ready  <= 1'b0;
        end else begin
            // --- Kiem tra giao thuc A1-A4 ---
            if (req_ready && resp_valid) begin
                errors = errors + 1;
                if (errors <= 10) $display("LOI A1 t=%0t: req_ready=1 va resp_valid=1 cung luc", $time);
            end

            if (prev_resp_valid && !prev_resp_ready) begin
                if (!resp_valid || (p !== prev_p)) begin
                    errors = errors + 1;
                    if (errors <= 10) $display("LOI A2 t=%0t: mat resp_valid hoac doi p khi chua lay ket qua", $time);
                end
            end

            if (resp_valid) begin
                if (rd == wr) begin
                    errors = errors + 1;
                    if (errors <= 10) $display("LOI A3 t=%0t: resp_valid=1 khi khong co yeu cau", $time);
                end
                if (^p === 1'bx) begin
                    errors = errors + 1;
                    if (errors <= 10) $display("LOI A3 t=%0t: p chua bit X khi resp_valid=1", $time);
                end
            end

            if (prev_req_valid && !prev_req_ready) begin
                if (!req_valid || (a !== prev_a) || (b !== prev_b)) begin
                    errors = errors + 1;
                    if (errors <= 10) $display("LOI A4 t=%0t: ben gui doi req_valid/a/b khi req_ready=0", $time);
                end
            end

            // (Giu nguyen toan bo phan // nhan ket qua va // nhan yeu cau dang co o day)
            // ...
// --- Do do phu (Buoc 5) ---
        if (resp_valid && !resp_ready) cov_backpressure = cov_backpressure + 1;
        if (req_valid && !req_ready)   cov_stall_req    = cov_stall_req + 1;
        if (req_valid && req_ready) begin
            if (a == '0 || b == '0)    cov_zero_op      = cov_zero_op + 1;
            if (a == '1 || b == '1)    cov_max_op       = cov_max_op + 1;
            if (prev_resp_valid && prev_resp_ready) cov_back2back = cov_back2back + 1;
        end
            // Cap nhat gia tri chu ky truoc (dat ngay truoc dau 'end' cua nhanh else)
            prev_resp_valid <= resp_valid;
            prev_resp_ready <= resp_ready;
            prev_p          <= p;
            prev_req_valid  <= req_valid;
            prev_req_ready  <= req_ready;
            prev_a          <= a;
            prev_b          <= b;
        // nhan ket qua
        if (resp_valid && resp_ready) begin
            if (rd == wr) begin
                errors = errors + 1;
                if (errors <= 10) $display("LOI t=%0t: ket qua thua p=0x%h", $time, p);
            end else begin
                if (p !== exp_q[rd % MAXQ]) begin
                    errors = errors + 1;
                    if (errors <= 10) $display("LOI t=%0t: ket qua thu %0d p=0x%h, mong doi 0x%h", $time, rd + 1, p, exp_q[rd % MAXQ]);
                end
                rd = rd + 1;
            end
            n_nhan = n_nhan + 1;
        end

        // nhan yeu cau
        if (req_valid && req_ready) begin
            exp_q[wr % MAXQ] = {{W{1'b0}}, a} * {{W{1'b0}}, b};
            wr = wr + 1;
        end
    end
end
    // TODO (buoc 4): kiem tra giao thuc A1-A4 (trong cung khoi always)
    // TODO (buoc 5): dem do phu (trong cung khoi always)

    // ---------- Chuong trinh chinh ----------
    int t;
    initial begin
        $dumpfile("sim/dump.vcd");
        $dumpvars(0, tb_mul16);
        rst = 1; req_valid = 0; a = '0; b = '0;
        repeat (3) @(posedge clk);
        #1;
        rst = 0;

        gui(16'd13,    16'd11);
        gui(16'd0,     16'd0);
        gui(16'd1,     16'd1);
        gui(16'hFFFF,  16'hFFFF);
        gui(16'h8000,  16'd2);
        gui(16'd3,     16'h8001);
        gui(16'd12345, 16'd0);
        gui(16'd0,     16'hFFFF);
        repeat (N) begin
            r = $urandom;
            if (r[1:0] == 2'b00) nghi(int'(r[3:2]));
	    r = $urandom;
            gui(r[15:0], r[31:16]);
        end

        // cho nhan het ket qua, toi da 2000 chu ky
        t = 0;
        while (n_nhan < n_gui && t < 2000) begin
            @(posedge clk);
            t = t + 1;
        end

        // TODO (buoc 5): in do phu va bao loi neu thieu
$display("COVERAGE: backpressure=%0d, stall_req=%0d, zero_op=%0d, max_op=%0d, back2back=%0d",
         cov_backpressure, cov_stall_req, cov_zero_op, cov_max_op, cov_back2back);
if (cov_backpressure == 0 || cov_stall_req == 0 || cov_zero_op == 0 || cov_max_op == 0) begin
    errors = errors + 1;
    $display("LOI COVERAGE: chua phu du cac tinh huong bat buoc");
end
        if (n_gui != N + 8) begin
            errors = errors + 1;
            $display("LOI: driver moi gui %0d/%0d yeu cau", n_gui, N + 8);
        end
        if (n_nhan != n_gui) begin
            errors = errors + 1;
            $display("LOI: gui %0d yeu cau, nhan %0d ket qua", n_gui, n_nhan);
        end
        if (errors == 0) $display("PASS: tb_mul16 %0d/%0d phep nhan dung", n_nhan, n_gui);
        else             $display("FAIL: tb_mul16 co %0d loi", errors);
        $finish;
    end

    // Chong treo
    initial begin
        #2000000;
        $display("FAIL: het thoi gian (gui %0d, nhan %0d)", n_gui, n_nhan);
        $finish;
    end
endmodule
