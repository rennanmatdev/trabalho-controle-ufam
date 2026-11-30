function bloco_hidraulico(sub,tipo,pos,ganhos)
% Constrói cada equação com blocos contínuos e operadores do Simulink.
par=dados_hidraulicos;
add_block('built-in/Subsystem',sub,'Position',pos);
switch tipo
case {'aberta','fechada','pressurizada'}
    if strcmp(tipo,'pressurizada')
        entradas({'x2','ut','uc'});
    else
        entradas({'x1','x2','ut','uc'});
    end
    if strcmp(tipo,'aberta')
        H='x2';
    else
        nodo('Fcn','Pressao do ar',{'x2'},'Expr',sprintf('%.17g*((%.17g/(%.17g-u))^%.17g-1)',par.pa,par.H2,par.H2,par.npol));
        H=soma('Carga da caixa','++',{'x2','Pressao do ar'});
    end
    if ~strcmp(tipo,'pressurizada')
        cte('Cota da caixa 1',par.h1);
        cte('Topo da caixa 2',par.H2);
        sinais={'Cota da caixa 1','x1','Topo da caixa 2'};
        if strcmp(tipo,'fechada'), sinais{4}='Pressao do ar'; end
        d=soma('Diferenca de carga',['++' repmat('-',1,numel(sinais)-2)],sinais);
        d=positivo('Retencao',d);
        q=gain('Condutancia do cano 1',1/par.R1h,d);
        if strcmp(tipo,'aberta')
            nodo('RelationalOperator','Teste Espaco na caixa',{'x2','Topo da caixa 2'},'Operator','<','OutDataTypeStr','boolean');
        nodo('DataTypeConversion','Espaco na caixa',{'Teste Espaco na caixa'},'OutDataTypeStr','double');
            q=produt('Enchimento autorizado','**',{q,'Espaco na caixa'});
        end
    end
    cte('Unidade',1);
    t=gain('Condutancia torneira',1/par.Rt,'ut');
    cte('Condutancia chuveiro',1/par.Rc);
    k=soma('Consumo em teste','++',{t,'Condutancia chuveiro'});
    k=gain('Perda em teste',par.R2h,k);
    k=soma('Divisor em teste','++',{'Unidade',k});
    teste=produt('Pressao de teste','*/',{H,k});
    cte('Limiar chuveiro',3.5);
    nodo('RelationalOperator','Teste Pressao suficiente',{teste,'Limiar chuveiro'},'Operator','>=','OutDataTypeStr','boolean');
        nodo('DataTypeConversion','Pressao suficiente',{'Teste Pressao suficiente'},'OutDataTypeStr','double');
    ch=produt('Chuveiro aberto','**',{'uc','Pressao suficiente'});
    c=gain('Consumo chuveiro',1/par.Rc,ch);
    k=soma('Condutancia total','++',{t,c});
    k=gain('Queda na rede',par.R2h,k);
    k=soma('Divisor de carga','++',{'Unidade',k});
    pn=produt('Pressao no ponto','*/',{H,k});
    qt=produt('Vazao torneira','**',{pn,t});
    qc=produt('Vazao chuveiro','**',{pn,c});
    if strcmp(tipo,'pressurizada')
        pe=gain('Pressao equivalente',1/(1+par.R2h/par.Rc),H);
        saidas({'pg','qt','qc','pno','peq'},{'Pressao do ar',qt,qc,pn,pe});
    else
        saidas({'q12','qt','qc','pno','pteste'},{q,qt,qc,pn,teste});
    end
case 'bomba'
    entradas({'x1','q','w','i','qb','pg','qt','qc'});
    w2=nodo('Math','Rotacao ao quadrado',{'w'},'Operator','square');
    q2=nodo('Math','Vazao ao quadrado',{'q'},'Operator','square');
    hb=soma('Carga da bomba','+-',{gain('Altura ideal',par.a0,w2),gain('Perda quadratica',par.a2,q2)});
    pot=produt('Potencia hidraulica','**',{gain('Pressao em Pa',par.rho*par.g,hb),'q'});
    cte('Rotacao minima',0.1);
    wm=nodo('MinMax','Rotacao protegida',{'w','Rotacao minima'},'Function','max','Inputs','2');
    th=produt('Torque hidraulico','*/',{pot,gain('Rendimento',par.eta,wm)});
    dx1=gain('Inverso area 1',1/par.A1,soma('Balanco caixa 1','+-',{'qb','q'}));
    dx2=gain('Inverso area 2',1/par.A2,soma('Balanco caixa 2','+--',{'q','qt','qc'}));
    cte('Cota da caixa 1',par.h1);cte('Topo da caixa 2',par.H2);
    dq=gain('Inverso inertancia',1/par.Lh,soma('Balanco de carga','++-+--',{'Cota da caixa 1','x1','Topo da caixa 2',hb,'pg',gain('Atrito no cano',par.R1h,'q')}));
    dw=gain('Inverso inercia',1/par.Jb,soma('Balanco de torque','+--',{gain('Torque motor',par.Kt,'i'),gain('Atrito viscoso',par.Bb,'w'),th}));
    saidas({'dx1','dx2','dq','dw'},{dx1,dx2,dq,dw});
case 'pi'
    entradas({'r','y','z'}); e=soma('Erro','+-',{'r','y'});
    cte('Equilibrio',ganhos(3));
    ux=soma('Comando livre','+++',{'Equilibrio',gain('Proporcional',ganhos(1),e),'z'});
    u=positivo('Limite de atuacao',ux);
    if numel(ganhos)>=4
        set_param([sub '/Limite de atuacao'],'UpperLimit',num2str(ganhos(4),17));
    end
    rec=gain('Realimentacao antiwindup',ganhos(2)/ganhos(1),soma('Residuo','+-',{u,ux}));
    dz=soma('Acao integral','++',{gain('Integral',ganhos(2),e),rec});
    saidas({'u','dz'},{u,dz});
end
if strcmp(tipo,'bomba')
    agrupar_blocos(sub,'Bomba',{'Rotacao ao quadrado','Vazao ao quadrado','Altura ideal','Perda quadratica','Carga da bomba','Pressao em Pa','Potencia hidraulica','Rotacao minima','Rotacao protegida','Rendimento','Torque hidraulico'});
    agrupar_blocos(sub,'Cano 1',{'Cota da caixa 1','Topo da caixa 2','Atrito no cano','Balanco de carga','Inverso inertancia'});
    agrupar_blocos(sub,'Caixa 1',{'Balanco caixa 1','Inverso area 1'});
    agrupar_blocos(sub,'Caixa 2',{'Balanco caixa 2','Inverso area 2'});
elseif strcmp(tipo,'aberta') || strcmp(tipo,'fechada')
    nomes={'Cota da caixa 1','Topo da caixa 2','Diferenca de carga','Retencao','Condutancia do cano 1'};
    if strcmp(tipo,'aberta'),nomes=[nomes {'Teste Espaco na caixa','Espaco na caixa','Enchimento autorizado'}];end
    agrupar_blocos(sub,'Cano 1',nomes);
end
Simulink.BlockDiagram.arrangeSystem(sub);
    function entradas(nomes)
        for j=1:numel(nomes), add_block('built-in/Inport',[sub '/' nomes{j}],'Port',num2str(j)); end
    end
    function saidas(nomes,fontes)
        for j=1:numel(nomes)
            dest=[sub '/' nomes{j}];
            add_block('built-in/Outport',dest,'Port',num2str(j));
            add_line(sub,[fontes{j} '/1'],[nomes{j} '/1'],'autorouting','on');
        end
    end
    function n=nodo(bloco,n,ins,varargin)
        add_block(['built-in/' bloco],[sub '/' n],varargin{:});
        for j=1:numel(ins),add_line(sub,[ins{j} '/1'],[n '/' num2str(j)],'autorouting','on');end
    end
    function n=cte(n,v),n=nodo('Constant',n,{},'Value',num2str(v,17));end
    function n=gain(n,v,x),n=nodo('Gain',n,{x},'Gain',num2str(v,17));end
    function n=soma(n,op,x),n=nodo('Sum',n,x,'Inputs',op);end
    function n=produt(n,op,x),n=nodo('Product',n,x,'Inputs',op);end
    function n=positivo(n,x),n=nodo('Saturate',n,{x},'LowerLimit','0','UpperLimit','inf');end
end
function par=dados_hidraulicos
q2_dados;
par.pa=pa;
par.H2=H2;
par.npol=npol;
par.h1=h1;
par.R1h=R1h;
par.Rt=Rt;
par.Rc=Rc;
par.R2h=R2h;
par.a0=a0;
par.a2=a2;
par.rho=rho;
par.g=g;
par.eta=eta;
par.A1=A1;
par.A2=A2;
par.Lh=Lh;
par.Jb=Jb;
par.Kt=Kt;
par.Bb=Bb;
end
