function salt_vanderpol_simulation()
    % Parameters
    mu = 2.0;       % Strength of non-linear fluid damping/mixing instability
    tspan = [0 40]; % Simulation time window (e.g., 0 to 40 minutes)
    
    % Initial Conditions
    % x0(1) = initial concentration deviation from baseline (e.g., 0.5 kg/m³)
    % x0(2) = initial rate of concentration change (mixing speed)
    x0 = [0.5; 0.0]; 
    
    % Execute Numerical Integration using the standard Runge-Kutta solver
    [t, states] = ode45(@(t, x) vanderpol_rhs(t, x, mu), tspan, x0);
    
    % Extract State Variables
    concentration_deviation = states(:, 1);
    rate_of_change = states(:, 2);
    
    % --- Plotting Results ---
    % Assign a handle 'fig' to the figure object so we can export it later
    fig = figure('Color', [1 1 1], 'Position', [100, 100, 800, 800]);
    
    % Subplot 1: Concentration Deviation Over Time
    subplot(2, 1, 1);
    plot(t, concentration_deviation, 'LineWidth', 2, 'Color', [0 0.4470 0.7410]);
    grid on;
    xlabel('Time (minutes)', 'FontSize', 11);
    ylabel('Concentration Deviation (kg/m³)', 'FontSize', 11);
    title('Salt Concentration Fluctuations Over Time', 'FontSize', 13);
    
    % Subplot 2: Phase Portrait (Velocity vs Concentration)
    subplot(2, 1, 2);
    plot(concentration_deviation, rate_of_change, 'LineWidth', 2, 'Color', [0.8500 0.3250 0.0980]);
    hold on;
    plot(x0(1), x0(2), 'ro', 'MarkerFaceColor', 'r', 'MarkerSize', 8); % Start point
    grid on;
    xlabel('Concentration Deviation (x)', 'FontSize', 11);
    ylabel('Mixing Rate of Change (dx/dt)', 'FontSize', 11);
    title('Phase Space: System Convergence to Stable Limit Cycle', 'FontSize', 13);
    legend('System Trajectory', 'Initial State', 'Location', 'best');
    
    % --- Save Final Result to JPEG ---
    filename = 'salt_simulation_output.jpg';
    print(fig, filename, '-djpeg', '-r300');

    fprintf('Saved file: %s\n', filename);
    
    % Check MATLAB version compatibility for modern high-quality export
    if ~isempty(which('exportgraphics'))
        % Preferred method for sharp, professional vector-to-raster export (R2020a and newer)
        exportgraphics(fig, filename, 'Resolution', 300);
    else
        % Legacy fallback method for older MATLAB installations
        saveas(fig, filename, 'jpeg');
    end
    
    fprintf('Success! Simulation complete. Plot saved to your workspace as: %s\n', filename);
end

% --- Right-Hand Side (RHS) System Definition Function ---
function dxdt = vanderpol_rhs(~, x, mu)
    % x(1) = Position / Concentration State
    % x(2) = Velocity / Mixing Velocity State
    
    dxdt = zeros(2,1); % Pre-allocate column vector
    
    % State equations mapping:
    % dx1/dt = x2
    % dx2/dt = mu * (1 - x1^2) * x2 - x1
    dxdt(1) = x(2);
    dxdt(2) = mu * (1 - x(1)^2) * x(2) - x(1);
end