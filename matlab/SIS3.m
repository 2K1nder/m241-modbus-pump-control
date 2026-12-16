
clear; clc;

plcIP = getenv('LAB_OPCUA_HOST');   
if isempty(plcIP), error('Set LAB_OPCUA_HOST for an isolated simulator.'); end
allowWrite = false; % The public version defaults to read-only access.
plcPort = 4840;              

namePV = 'rPT01_Pressure';   
nameSP = 'rPIC01_SP';       
nameF  = 'rP01_FreqAct';     

T     = 40;    
dt    = 0.25;  
spNew = 2.5; 

ua = opcua(plcIP, plcPort);
connect(ua);                               
fprintf('Подключено к OPC UA серверу %s:%d\n', plcIP, plcPort);

fprintf(['\nВ окне сервера раскройте "M241-M251 data" и кнопкой Add Node\n' ...
         'добавьте ПО ПОРЯДКУ:\n  1) GVL.%s\n  2) GVL.%s\n  3) GVL.%s\n' ...
         'затем нажмите OK.\n\n'], namePV, nameSP, nameF);
sel = browseNamespace(ua);
if numel(sel) ~= 3
    disconnect(ua);
    error('Нужно выбрать ровно 3 переменные: давление, уставку и частоту.');
end
nPV = sel(1); nSP = sel(2); nF = sel(3);
fprintf('Выбрано: %s, %s, %s\n', nPV.Name, nSP.Name, nF.Name);
nodes = [nPV, nSP, nF];

fig = figure('Name', 'SIS 3: M241 -> MATLAB по OPC UA', 'Color', 'w');
ax1 = subplot(2,1,1); hold(ax1, 'on'); grid(ax1, 'on');
hPV = animatedline(ax1, 'LineWidth', 1.5, 'Color', [0 0.45 0.74]);
hSP = animatedline(ax1, 'LineWidth', 1.5, 'Color', [0.85 0.33 0.10], ...
                   'LineStyle', '--');
ylabel(ax1, 'Давление, бар');
title(ax1, 'Тренд по OPC UA: чтение из M241, запись уставки из MATLAB');
legend(ax1, [hPV hSP], {'PV (PT01)', 'SP (PIC01)'}, 'Location', 'best');
xlim(ax1, [0 T]);

ax2 = subplot(2,1,2); grid(ax2, 'on');
hF = animatedline(ax2, 'LineWidth', 1.5, 'Color', [0.47 0.67 0.19]);
xlabel(ax2, 'Время, с'); ylabel(ax2, 'Частота, Гц');
xlim(ax2, [0 T]);

N  = round(T/dt);
t  = nan(N,1); pv = t; sp = t; f = t;
spWritten = false;
t0 = tic;
for k = 1:N

    if allowWrite && ~spWritten && toc(t0) >= T/2
        writeValue(ua, nSP, spNew);
        spWritten = true;
        xline(ax1, toc(t0), ':', sprintf('SP = %.1f из MATLAB', spNew));
        fprintf('MATLAB записал уставку SP = %.2f бар\n', spNew);
    end


    v = readValue(ua, nodes);
    if ~iscell(v), v = num2cell(v); end
    t(k)  = toc(t0);
    pv(k) = double(v{1});
    sp(k) = double(v{2});
    f(k)  = double(v{3});

    addpoints(hPV, t(k), pv(k));
    addpoints(hSP, t(k), sp(k));
    addpoints(hF,  t(k), f(k));
    drawnow limitrate;

    pause(dt);
end

saveas(fig, 'new_capture.png');
results = table(t, pv, sp, f, ...
    'VariableNames', {'t_s', 'PV_bar', 'SP_bar', 'Freq_Hz'});
writetable(results, 'new_capture.csv');
disconnect(ua);
fprintf('Готово: new_capture.png и new_capture.csv в папке %s\n', pwd);
