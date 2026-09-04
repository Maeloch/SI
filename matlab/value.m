%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Value                                                                   %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
classdef value

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Propriétés                                                              %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    properties
        n = 0.0; % valeur
        u = 0.0; % incertitudes
    end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Méthodes                                                                %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    methods
        
        
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        function res = isvalue(v)
            res = isa(v,'value');
        end
        function disp(v)
            for i=1:length(v)
                fprintf('%g ± %g\n',v(i).n,v(i).u);
            end
        end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        function obj = value(varargin)
            if nargin == 0
                obj.n = 0;
                obj.u = 0;
                %obj = class(obj,'value');
            elseif nargin == 1
                if ~isa(varargin{1},'value')
                    obj.n = varargin{1};
                    obj.u = 0;
                    %obj = class(obj, 'value');
                else
                    obj = varargin{1};
                end
            elseif nargin == 2
                if isnumeric(varargin{1}) && isnumeric(varargin{2})
                    obj.n = varargin{1};
                    obj.u = varargin{2};
                    %obj = class(obj, 'MaClass');
                else
                    error('Wrong input values, should be ''double''.');
                end
            else
                obj.n = 0;
                obj.u = 0;
                error('Bad number of input for value constructor');
            end
        end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%     value(const value& v){n=v.n; u=v.u;} % function = définie par défaut

        % operators = + - * /
        function obj = equal(v)
            if isnumeric(v)
                obj = value(v,0);
            else
                obj = value(v.n,v.u);
            end
        end
        function obj = plus(v1,v2)
            if ~isnumeric(v1) && ~isnumeric(v2)
                obj = value(v1.n+v2.n,sqrt(v1.u.*v1.u+v2.u.*v2.u));
            elseif ~isnumeric(v1) && isnumeric(v2)
                obj = value(v1.n+v2,sqrt(v1.u*v1.u+0));
            elseif ~isnumeric(v2) && isnumeric(v1)
                obj = value(v1+v2.n,sqrt(0+v2.u.*v2.u));
            else
                error('Wrong input value, should be ''double'' or ''value''.');
            end
        end
        function obj = minus(v1,v2)
            if ~isnumeric(v1) && ~isnumeric(v2)
                obj = value(v1.n-v2.n,sqrt(v1.u*v1.u+v2.u*v2.u));
            elseif ~isnumeric(v1) && isnumeric(v2)
                obj = value(v1.n-v2,sqrt(v1.u*v1.u+0));
            elseif ~isnumeric(v2) && isnumeric(v1)
                obj = value(v1-v2.n,sqrt(0+v2.u.*v2.u));
            else
                error('Wrong input value, should be ''double'' or ''value''.');
            end
        end
        function obj = mtimes(v1,v2)
            if ~isnumeric(v1) && ~isnumeric(v2)
                obj = value(v1.n*v2.n,sqrt(power(v1.n*v2.u,2)+power(v2.n*v1.u,2)));
            elseif ~isnumeric(v1) && isnumeric(v2)
                obj = value(v1.n*v2,sqrt(power(v1.n*0,2)+power(v2*v1.u,2)));
            elseif ~isnumeric(v2) && isnumeric(v1)
                obj = value(v1*v2.n,sqrt(power(v1*v2.u,2)+power(v2.n*0,2)));
            else
                error('Wrong input value, should be ''double'' or ''value''.');
            end
        end
        function obj = mrdivide(v1,v2)
            if ~isnumeric(v1) && ~isnumeric(v2)
                obj = value(v1.n/v2.n,sqrt(power(v1.u/v2.n,2)+power(v1.n*v2.u/power(v2.n,2),2)));
            elseif ~isnumeric(v1) && isnumeric(v2)
                obj = value(v1.n/v2,sqrt(power(v1.u/v2,2)+power(v1.n*0/power(v2,2),2)));
            elseif ~isnumeric(v2) && isnumeric(v1)
                obj = value(v1/v2.n,sqrt(power(0/v2.n,2)+power(v1*v2.u/power(v2.n,2),2)));
            else
                error('Wrong input value, should be ''double'' or ''value''.');
            end
        end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        % Operators ./ .*
        function obj = rdivide(v1,v2)
            if ~isnumeric(v1) && ~isnumeric(v2)
                obj = value(v1.n./v2.n,sqrt(power(v1.u./v2.n,2)+power(v1.n.*v2.u./power(v2.n,2),2)));
            elseif ~isnumeric(v1) && isnumeric(v2)
                obj = value(v1.n./v2,sqrt(power(v1.u./v2,2)+power(v1.n.*0./power(v2,2),2)));
            elseif ~isnumeric(v2) && isnumeric(v1)
                obj = value(v1./v2.n,sqrt(power(0./v2.n,2)+power(v1.*v2.u./power(v2.n,2),2)));
            else
                error('Wrong input value, should be ''double'' or ''value''.');
            end
        end
        function obj = times(v1,v2)
            if ~isnumeric(v1) && ~isnumeric(v2)
                obj = value(v1.n.*v2.n,sqrt(power(v1.n.*v2.u,2)+power(v2.n.*v1.u,2)));
            elseif ~isnumeric(v1) && isnumeric(v2)
                obj = value(v1.n*v2,sqrt(power(v1.n*0,2)+power(v2*v1.u,2)));
            elseif ~isnumeric(v2) && isnumeric(v1)
                obj = value(v1*v2.n,sqrt(power(v1*v2.u,2)+power(v2.n*0,2)));
            else
                error('Wrong input value, should be ''double'' or ''value''.');
            end
        end
        
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        % fonctions - +
        function obj = uminus(v)
            obj = value(-v.n,+v.u);
        end
        function obj = uplus(v)
            obj = value(+v.n,+v.u);
        end
        
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        % tests > >= < <= == ~=
        function res = gt(v1,v2)
            if ~isnumeric(v1) && ~isnumeric(v2)
                res = v1.n>v2.n;
            elseif ~isnumeric(v1) && isnumeric(v2)
                res = v1.n>v2;
            elseif ~isnumeric(v2) && isnumeric(v1)
                res = v1  >v2.n;
            else
                error('Wrong input value, should be ''double'' or ''value''.');
            end
        end
        function res = ge(v1,v2)
            if ~isnumeric(v1) && ~isnumeric(v2)
                res = v1.n>=v2.n;
            elseif ~isnumeric(v1) && isnumeric(v2)
                res = v1.n>=v2;
            elseif ~isnumeric(v2) && isnumeric(v1)
                res = v1  >=v2.n;
            else
                error('Wrong input value, should be ''double'' or ''value''.');
            end
        end
        function res = lt(v1,v2)
            if ~isnumeric(v1) && ~isnumeric(v2)
                res = v1.n<v2.n;
            elseif ~isnumeric(v1) && isnumeric(v2)
                res = v1.n<v2;
            elseif ~isnumeric(v2) && isnumeric(v1)
                res = v1  <v2.n;
            else
                error('Wrong input value, should be ''double'' or ''value''.');
            end
        end
        function res = le(v1,v2)
            if ~isnumeric(v1) && ~isnumeric(v2)
                res = v1.n<=v2.n;
            elseif ~isnumeric(v1) && isnumeric(v2)
                res = v1.n<=v2;
            elseif ~isnumeric(v2) && isnumeric(v1)
                res = v1  <=v2.n;
            else
                error('Wrong input value, should be ''double'' or ''value''.');
            end
        end
        function res = eq(v1,v2)
            if ~isnumeric(v1) && ~isnumeric(v2)
                res = v1.n==v2.n;
            elseif ~isnumeric(v1) && isnumeric(v2)
                res = v1.n==v2;
            elseif ~isnumeric(v2) && isnumeric(v1)
                res = v1  ==v2.n;
            else
                error('Wrong input value, should be ''double'' or ''value''.');
            end
        end
        function res = ne(v1,v2)
            if ~isnumeric(v1) && ~isnumeric(v2)
                res = v1.n~=v2.n;
            elseif ~isnumeric(v1) && isnumeric(v2)
                res = v1.n~=v2;
            elseif ~isnumeric(v2) && isnumeric(v1)
                res = v1  ~=v2.n;
            else
                error('Wrong input value, should be ''double'' or ''value''.');
            end
        end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        % fonction exp log sqrt power mpower
        function obj = exp(v)
            obj = value(exp(v.n),sqrt(power(exp(v.n).*v.u,2)));
        end
        function obj = log(v)
            obj = value(log(v.n),sqrt(power(v.u/v.n,2)));
        end
        function obj = log10(v)
            obj = value(log10(v.n),sqrt(power(v.u/(v.n*log(10)),2)));
        end
        function obj = log2(v)
            obj = value(log2(v.n),sqrt(power(v.u/(v.n*log(2)),2)));
        end
        function obj = sqrt(v)
            obj = value(sqrt(v.n),sqrt(power(v.u/(2*sqrt(v.n)),2)));
        end
        function obj = power(v,p)
            obj = value(power(v.n,p),sqrt(power(v.u*p*power(v.n,p-1),2)));
        end
        function obj = mpower(v,p)
            obj = power(v,p);
        end
        function obj = abs(v)
            obj = value(abs(v.n),v.u);
        end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        % fonctions trigonometriques
        function obj = sin(v)
            obj = value(sin(v.n),sqrt(power(v.u.*cos(v.n),2)));
        end
        function obj = cos(v)
            obj = value(cos(v.n),sqrt(power(v.u.*sin(v.n),2)));
        end
        function obj = tan(v)
            obj = value(tan(v.n),sqrt(power(v.u./power(cos(v.n),2),2)));
        end
        function obj = asin(v)
            obj = value(asin(v.n),sqrt(power(v.u./sqrt(1-power(v.n,2)),2)));
        end
        function obj = acos(v)
            obj = value(acos(v.n),sqrt(power(v.u./sqrt(1-power(v.n,2)),2)));
        end
        function obj = atan(v)
            obj = value(atan(v.n),sqrt(power(v.u./(1+power(v.n,2)),2)));
        end
        % atan2(y,x) : y=v1, x=v2
        function obj = atan2(v1,v2)
            if ~isnumeric(v1) && ~isnumeric(v2)
                d = power(v1.n,2)+power(v2.n,2);
                obj = value(atan2(v1.n,v2.n),sqrt(power(v2.n./d.*v1.u,2)+power(v1.n./d.*v2.u,2)));
            elseif ~isnumeric(v1) && isnumeric(v2)
                d = power(v1.n,2)+power(v2,2);
                obj = value(atan2(v1.n,v2),sqrt(power(v2./d.*v1.u,2)));
            elseif ~isnumeric(v2) && isnumeric(v1)
                d = power(v1,2)+power(v2.n,2);
                obj = value(atan2(v1,v2.n),sqrt(power(v1./d.*v2.u,2)));
            else
                error('Wrong input value, should be ''double'' or ''value''.');
            end
        end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        % fonctions hyperboliques
        function obj = sinh(v)
            obj = value(sinh(v.n),sqrt(power(v.u.*cosh(v.n),2)));
        end
        function obj = cosh(v)
            obj = value(cosh(v.n),sqrt(power(v.u.*sinh(v.n),2)));
        end
        function obj = tanh(v)
            obj = value(tanh(v.n),sqrt(power(v.u./power(cosh(v.n),2),2)));
        end
        function obj = asinh(v)
            obj = value(asinh(v.n),sqrt(power(v.u./sqrt(power(v.n,2)+1),2)));
        end
        function obj = acosh(v)
            obj = value(acosh(v.n),sqrt(power(v.u./sqrt(power(v.n,2)-1),2)));
        end
        function obj = atanh(v)
            obj = value(atanh(v.n),sqrt(power(v.u./(1-power(v.n,2)),2)));
        end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        % fonctions d'erreur (loi normale)
        function obj = erf(v)
            obj = value(erf(v.n),sqrt(power(v.u.*2/sqrt(pi).*exp(-power(v.n,2)),2)));
        end
        function obj = erfc(v)
            obj = value(erfc(v.n),sqrt(power(v.u.*2/sqrt(pi).*exp(-power(v.n,2)),2)));
        end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        % racine cubique (via power ; racine reelle non garantie si v.n<0)
        function obj = cbrt(v)
            obj = power(v,1/3);
        end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        % incertitude relative
        function res = urel(v)
            res = abs(v.u/v.n);
        end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        % sum mean max min
        function obj = sum(v)
            obj = value();
            for i=1:length(v)
                obj = obj + v(i);
            end
        end
        function obj = mean(v)
            obj = sum(v)/length(v);
        end
        function obj = max(v)
            obj = value(-1e100,0);
            for i=1:length(v)
                if v(i)>obj 
                    obj=v(i);
                end
            end
        end
        function obj = min(v)
            obj = value(+1e100,0);
            for i=1:length(v)
                if v(i)<obj 
                    obj=v(i);
                end
            end
        end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        function res = isemty(v)
            res = (v.n==[]);
        end
        function obj = novoid(v)
            i=1;
            obj=[];
            for j=1:length(v)
                if ~isempty(v(j).n)
                    obj(i) = v(j).n;
                    i=i+1;
                end
            end
        end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    end
end


