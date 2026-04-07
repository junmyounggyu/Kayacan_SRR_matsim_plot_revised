% run_curv_PD.m
% 논문 Fig.14, 15, 16 재현 (디지털 제어 특성 반영)
function run_curv_PD()
clear; clc;
addpath('core');
addpath('models');
mdl = 'SRR_PD';
load_system(mdl);

v_d = 0.5; e_target = 1.0;
Omega = -v_d / e_target;
T_sim = 2*pi / abs(Omega);   % 원 한 바퀴 주기 ≈ 12.57 s
step_list = [0.001, 0.1, 0.15];
results_curv_PD = struct();

fprintf('=== 곡선 궤적 PD 시뮬레이션 ===\n');

% 1. 플랜트(구)의 자연스러운 물리 현상을 시뮬레이션하기 위해 가변 스텝 솔버 사용
set_param(mdl, 'SolverType', 'Variable-step'); 
set_param(mdl, 'Solver', 'ode45'); % 물리 엔진 역할을 할 정밀한 솔버

for i = 1:length(step_list)
    dt = step_list(i);
    fprintf('샘플링 주기 %.3f s 실행 중...\n', dt);
    
    % 2. Simulink의 ZOH 블록이 dt 값을 사용할 수 있도록 base workspace에 변수 전달
    assignin('base', 'dt', dt); 
    assignin('base', 'Kp', 1.0);
    assignin('base', 'Kv', 1.0);
    
    simOut = sim(mdl, 'StopTime', num2str(T_sim));
    N  = length(simOut.tout);
    
    q  = reshape(simOut.q_out,  4, N)';
    dq = reshape(simOut.dq_out, 4, N)';
    
    results_curv_PD(i).dt   = dt;
    results_curv_PD(i).tout = simOut.tout;
    results_curv_PD(i).q    = q;
    results_curv_PD(i).dq   = dq;
end

% 3. 결과를 다시 results 폴더에 저장 (상위 폴더 문제가 해결되었다고 가정)
save('results/results_curv_PD.mat', 'results_curv_PD');
fprintf('결과 저장 완료: results_curv_PD.mat\n');
end