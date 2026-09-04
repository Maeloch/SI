function [ val, unc ] = cons( symbol_name )

    tmp = phyc(symbol_name);
    val = tmp.n;
    unc = tmp.u;
    
end

