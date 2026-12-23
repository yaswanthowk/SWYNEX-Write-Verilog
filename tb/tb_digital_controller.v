// Self-checking test for digital_controller. Simulation only.
// Run from the repository folder, because file paths are relative to it.
//
// Reads   input/original/practice-data.csv
//         input/synthetic/synthetic-cases.csv
// Writes  output/practice-data-results.csv, output/synthetic-results.csv,
//         output/validation-results.csv, output/simulation-log.txt,
//         output/waveform.vcd

`timescale 1ns / 1ps

module tb_digital_controller;

    localparam W = 8 * 32;                // text field: up to 32 characters

    reg  reset, enable, input_a, input_b;
    wire out;

    digital_controller dut (
        .reset(reset), .enable(enable),
        .input_a(input_a), .input_b(input_b), .out(out)
    );

    // Current CSV record: case_id, reset, enable, input_a, input_b, expected
    reg [W-1:0] field [0:5];
    reg [W-1:0] observed;
    reg [W-1:0] syn_id  [1:4];
    reg [W-1:0] syn_exp [1:4];
    reg [W-1:0] syn_obs [1:4];
    reg         got_record;
    reg         ok, syn_missing_ok, syn_value_ok, unknown_ok;
    integer     n_fields, log, csv, src, i;
    integer     practice_rows, practice_pass, syn_rows;

    // Read one non-blank line and split it on commas. Nothing is filled in.
    task read_record(input integer fd);
        integer c;
        integer n;
        reg     done;
        begin
            for (n = 0; n < 6; n = n + 1) field[n] = 0;
            n_fields = 1; got_record = 0; done = 0;
            while (!done) begin
                c = $fgetc(fd);
                if (c == -1) done = 1;
                else if (c == "\n") done = got_record;
                else if (c != 13) begin             // 13 = CR, for Windows line endings
                    got_record = 1;
                    if (c == ",") n_fields = n_fields + 1;
                    else if (n_fields <= 6)
                        field[n_fields-1] = (field[n_fields-1] << 8) | c[7:0];
                end
            end
        end
    endtask

    function is_bit(input [W-1:0] text);
        is_bit = (text == "0") || (text == "1");
    endfunction

    // Check the record, then drive the module only if all four inputs are valid.
    task apply_record;
        begin
            if      (field[1] == 0) observed = "INVALID_MISSING:reset";
            else if (field[2] == 0) observed = "INVALID_MISSING:enable";
            else if (field[3] == 0) observed = "INVALID_MISSING:input_a";
            else if (field[4] == 0) observed = "INVALID_MISSING:input_b";
            else if (!is_bit(field[1])) observed = "INVALID_VALUE:reset";
            else if (!is_bit(field[2])) observed = "INVALID_VALUE:enable";
            else if (!is_bit(field[3])) observed = "INVALID_VALUE:input_a";
            else if (!is_bit(field[4])) observed = "INVALID_VALUE:input_b";
            else begin
                reset   = (field[1] == "1");
                enable  = (field[2] == "1");
                input_a = (field[3] == "1");
                input_b = (field[4] == "1");
                #5;                       // let the output settle, then sample
                if      (out === 1'b0) observed = "0";
                else if (out === 1'b1) observed = "1";
                else                   observed = "UNKNOWN";
                #5;
            end
            ok = (n_fields == 6) && (observed == field[5]);
        end
    endtask

    task show_record;
        begin
            $display("  %0s  reset=%0s enable=%0s input_a=%0s input_b=%0s  expected=%0s observed=%0s  %0s",
                field[0], shown(field[1]), shown(field[2]), shown(field[3]), shown(field[4]),
                field[5], observed, verdict(ok));
            $fdisplay(log, "  %0s  reset=%0s enable=%0s input_a=%0s input_b=%0s  expected=%0s observed=%0s  %0s",
                field[0], shown(field[1]), shown(field[2]), shown(field[3]), shown(field[4]),
                field[5], observed, verdict(ok));
            $fwrite(csv, "%0s,", field[0]);
            for (i = 1; i <= 4; i = i + 1)
                if (field[i] == 0) $fwrite(csv, ",");
                else               $fwrite(csv, "%0s,", field[i]);
            $fdisplay(csv, "%0s,%0s,%0s", field[5], observed, verdict(ok));
        end
    endtask

    function [W-1:0] shown(input [W-1:0] text);
        shown = (text == 0) ? "<empty>" : text;
    endfunction

    function [8*4-1:0] verdict(input pass);
        verdict = pass ? "PASS" : "FAIL";
    endfunction

    task say(input [8*80-1:0] text);
        begin
            $display("%0s", text);
            $fdisplay(log, "%0s", text);
        end
    endtask

    task check_unknown(input r, input e, input a, input b, input expected);
        begin
            reset = r; enable = e; input_a = a; input_b = b;
            #5;
            ok = (out === expected);
            unknown_ok = unknown_ok && ok;
            $display("  reset=%b enable=%b input_a=%b input_b=%b  expected=%b observed=%b  %0s",
                reset, enable, input_a, input_b, expected, out, verdict(ok));
            $fdisplay(log, "  reset=%b enable=%b input_a=%b input_b=%b  expected=%b observed=%b  %0s",
                reset, enable, input_a, input_b, expected, out, verdict(ok));
            #5;
        end
    endtask

    initial begin
        $dumpfile("output/waveform.vcd");
        $dumpvars(0, reset, enable, input_a, input_b, out);
        log = $fopen("output/simulation-log.txt", "w");
        practice_rows = 0; practice_pass = 0; syn_rows = 0;
        syn_missing_ok = 1; syn_value_ok = 1; unknown_ok = 1;
        for (i = 1; i <= 4; i = i + 1) begin
            syn_id[i] = "none"; syn_exp[i] = "none"; syn_obs[i] = "none";
        end
        say("SWYNEX Task 2 - Write Verilog - simulation log");

        // 1. Normal input: the 16 supplied rows
        say("[PRACTICE] expected_output from file vs output of the Verilog module");
        src = $fopen("input/original/practice-data.csv", "r");
        csv = $fopen("output/practice-data-results.csv", "w");
        if (src == 0 || csv == 0 || log == 0) begin
            $display("FAIL: cannot open files. Run from the repository folder.");
            $finish(0);
        end
        $fdisplay(csv, "case_id,reset,enable,input_a,input_b,expected_output,observed_output,pass_fail");
        read_record(src);                 // header
        read_record(src);
        while (got_record) begin
            apply_record;
            show_record;
            practice_rows = practice_rows + 1;
            if (ok) practice_pass = practice_pass + 1;
            read_record(src);
        end
        $fclose(src); $fclose(csv);
        $display("  %0d of %0d rows match", practice_pass, practice_rows);
        $fdisplay(log, "  %0d of %0d rows match", practice_pass, practice_rows);

        // 2. Synthetic invalid records: S01-S02 missing, S03-S04 bad value
        say("[SYNTHETIC] invalid records must be rejected, not repaired");
        src = $fopen("input/synthetic/synthetic-cases.csv", "r");
        csv = $fopen("output/synthetic-results.csv", "w");
        if (src == 0 || csv == 0) begin
            $display("FAIL: cannot open the synthetic case files.");
            $finish(0);
        end
        $fdisplay(csv, "case_id,reset,enable,input_a,input_b,expected_result,observed_result,pass_fail");
        read_record(src);
        read_record(src);
        while (got_record) begin
            apply_record;
            show_record;
            syn_rows = syn_rows + 1;
            if (syn_rows <= 4) begin
                syn_id[syn_rows]  = field[0];
                syn_exp[syn_rows] = field[5];
                syn_obs[syn_rows] = observed;
            end
            if (syn_rows <= 2) syn_missing_ok = syn_missing_ok && ok;
            else               syn_value_ok   = syn_value_ok && ok;
            read_record(src);
        end
        $fclose(src); $fclose(csv);
        syn_missing_ok = syn_missing_ok && (syn_rows == 4);
        syn_value_ok   = syn_value_ok   && (syn_rows == 4);

        // 3. Unknown (x) signals driven straight into the module
        say("[UNKNOWN] x on a module input (extra check, synthetic)");
        check_unknown(1'b0, 1'b1, 1'b1, 1'bx, 1'bx);   // x reaches the output
        check_unknown(1'bx, 1'b1, 1'b1, 1'b1, 1'bx);
        check_unknown(1'b1, 1'bx, 1'bx, 1'bx, 1'b0);   // reset still forces 0

        // 4. Complete the supplied template (same IDs and columns)
        csv = $fopen("output/validation-results.csv", "w");
        $fdisplay(csv, "test_id,test_case,expected,observed,pass_fail,evidence");
        ok = (practice_rows == 16) && (practice_pass == 16);
        $fdisplay(csv, "T01,Normal input,16 of 16 practice rows match expected_output,%0d of %0d practice rows match expected_output,%0s,output/practice-data-results.csv; output/simulation-log.txt [PRACTICE]",
            practice_pass, practice_rows, verdict(ok));
        $fdisplay(csv, "T02,Missing or empty input,%0s=%0s; %0s=%0s,%0s=%0s; %0s=%0s,%0s,output/synthetic-results.csv rows S01 and S02; output/simulation-log.txt [SYNTHETIC]",
            syn_id[1], syn_exp[1], syn_id[2], syn_exp[2],
            syn_id[1], syn_obs[1], syn_id[2], syn_obs[2], verdict(syn_missing_ok));
        $fdisplay(csv, "T03,Constraint violation,%0s=%0s; %0s=%0s,%0s=%0s; %0s=%0s,%0s,output/synthetic-results.csv rows S03 and S04; output/simulation-log.txt [SYNTHETIC]",
            syn_id[3], syn_exp[3], syn_id[4], syn_exp[4],
            syn_id[3], syn_obs[3], syn_id[4], syn_obs[4], verdict(syn_value_ok));
        $fclose(csv);

        say("[TEMPLATE] validation-template.csv, completed");
        say({"  T01  Normal input            ", verdict(ok)});
        say({"  T02  Missing or empty input  ", verdict(syn_missing_ok)});
        say({"  T03  Constraint violation    ", verdict(syn_value_ok)});
        say({"OVERALL ", verdict(ok && syn_missing_ok && syn_value_ok && unknown_ok)});
        $fclose(log);
        $finish(0);
    end

endmodule
