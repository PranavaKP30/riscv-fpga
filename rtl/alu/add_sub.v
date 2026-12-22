module add_sub(
    input a, b, cin,
    output sum, cout);

    wire temp_a;
    assign temp_a = a ^ cin;
    
    assign sum = temp_a ^ b ^ cin;
    assign cout = (temp_a & b) | (temp_a & cin) | (temp_a & cin);
endmodule
