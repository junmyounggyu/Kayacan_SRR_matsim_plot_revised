% plot_curvilinear_comparison.m
function plot_curvilinear_comparison()
clear; clc;
addpath('results');

R        = 0.2;
v_d      = 0.5;
e_target = 1.0;
Omega    = -v_d / e_target;   % = -0.5 rad/s
T_sim    = 2*pi / abs(Omega); % 원 한 바퀴 주기 ≈ 12.57 s

%% 목표 원형 궤적 (기하학적 원 공식)
t_ref = linspace(0, T_sim, 2000);
x_ref = e_target * (cos(Omega * t_ref) - 1);
y_ref = e_target * sin(Omega * t_ref);

%% 결과 로드
load('results/results_curv_PD.mat');
load('results/results_curv_PDFC.mat'); 

step_list = [0.001, 0.1, 0.15];

%% 2x3 서브플롯 생성 (위: PD, 아래: PDFC)
% 위아래 두 줄을 출력해야 하므로 창의 세로 길이를 늘렸습니다.
figure('Name', 'Curvilinear Comparison: PD vs PDFC', 'Position', [100, 100, 1200, 700]);

for i = 1:3
    % ==================== 1. PD 제어 결과 처리 ====================
    res_PD  = results_curv_PD(i);
    tout_PD = res_PD.tout;
    
    % PD 이상적인 로봇 위치 및 실제 궤적 복원
    x_ideal_PD = e_target * (cos(Omega * tout_PD) - 1);
    y_ideal_PD = e_target * sin(Omega * tout_PD);
    
    phi_actual_PD = res_PD.q(:,3);
    phi_d_PD      = (v_d / (R * Omega)) * (1 - cos(Omega * tout_PD));
    error_phi_PD  = phi_actual_PD - phi_d_PD;
    lateral_err_PD = R * error_phi_PD;
    
    x_PD = x_ideal_PD + lateral_err_PD .* cos(Omega * tout_PD);
    y_PD = y_ideal_PD + lateral_err_PD .* sin(Omega * tout_PD);
    
    % --- PD 플롯 (위쪽 행: 1, 2, 3) ---
    subplot(2, 3, i);
    plot(x_ref, y_ref, 'k--', 'LineWidth', 2, 'DisplayName', 'Reference'); hold on;
    plot(x_PD, y_PD, 'b-', 'LineWidth', 1.5, 'DisplayName', 'PD Actual');
    xlabel('X (m)'); ylabel('Y (m)');
    title(sprintf('PD: dt = %.3f s', step_list(i))); 
    legend('Location', 'best'); grid on; axis equal;
    xlim([-2.5 0.5]); ylim([-1.5 1.5]); % 축 고정
    legend('Location', 'southwest');
    % ==================== 2. PDFC 제어 결과 처리 ====================
    res_PDFC  = results_curv_PDFC(i);
    tout_PDFC = res_PDFC.tout;
    
    % PDFC 이상적인 로봇 위치 및 실제 궤적 복원
    x_ideal_PDFC = e_target * (cos(Omega * tout_PDFC) - 1);
    y_ideal_PDFC = e_target * sin(Omega * tout_PDFC);
    
    phi_actual_PDFC = res_PDFC.q(:,3);
    phi_d_PDFC      = (v_d / (R * Omega)) * (1 - cos(Omega * tout_PDFC));
    error_phi_PDFC  = phi_actual_PDFC - phi_d_PDFC;
    lateral_err_PDFC = R * error_phi_PDFC;
    
    x_PDFC = x_ideal_PDFC + lateral_err_PDFC .* cos(Omega * tout_PDFC);
    y_PDFC = y_ideal_PDFC + lateral_err_PDFC .* sin(Omega * tout_PDFC);
    
    % --- PDFC 플롯 (아래쪽 행: 4, 5, 6) ---
    subplot(2, 3, i + 3);
    plot(x_ref, y_ref, 'k--', 'LineWidth', 2, 'DisplayName', 'Reference'); hold on;
    plot(x_PDFC, y_PDFC, 'r-', 'LineWidth', 1.5, 'DisplayName', 'PDFC Actual');
    xlabel('X (m)'); ylabel('Y (m)');
    title(sprintf('PDFC: dt = %.3f s', step_list(i))); 
    legend('Location', 'best'); grid on; axis equal;
    xlim([-2.5 0.5]); ylim([-1.5 1.5]); % 축 고정
    legend('Location', 'southwest');
end

sgtitle('Circular Trajectory Comparison - PD (Top) vs PDFC (Bottom)');
end