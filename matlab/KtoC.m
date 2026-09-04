function res = KtoC(val)

if val<0; warning('Absolute temperature cannot be negative!'); end

    res = (val - 273.15);
        
end