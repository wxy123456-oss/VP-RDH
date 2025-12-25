function optimalProjection_DQN = DQN_main(~)

%% 1. 读入 Lena 图像
img = imread('1.bmp');   % 确保路径正确
if size(img,3) == 3
    img = rgb2gray(img);
end
img = double(img);

%% 2. 提取不重叠 2×2 块，构成原始向量
blocks = extractBlocks2x2(img);   % [N × 4]

%% 3. 生成 {±1}^4 投影向量集合
P = dec2bin(0:15) - '0';
P(P==0) = -1;        % 0 → -1
projectionSet = P;  % [16 × 4]

%% 4. 创建强化学习环境
env = ProjectionEnv(blocks, projectionSet);

%% 5. 构建 DQN 网络
numActions = size(projectionSet,1);

layers = [
    featureInputLayer(3,'Normalization','none','Name','state')
    fullyConnectedLayer(64)
    reluLayer
    fullyConnectedLayer(64)
    reluLayer
    fullyConnectedLayer(numActions)
];

criticOpts = rlRepresentationOptions('LearnRate',1e-3);
critic = rlQValueRepresentation( ...
    layers, ...
    getObservationInfo(env), ...
    getActionInfo(env), ...
    'Observation','state', ...
    criticOpts);

%% 6. 创建 DQN Agent
agentOpts = rlDQNAgentOptions( ...
    'DiscountFactor',1, ...
    'MiniBatchSize',64, ...
    'ExperienceBufferLength',5e4, ...
    'UseDoubleDQN',true);

agent = rlDQNAgent(critic, agentOpts);

%% 7. 训练
trainOpts = rlTrainingOptions( ...
    'MaxEpisodes',1500, ...
    'MaxStepsPerEpisode',1, ...
    'Verbose',false, ...
    'Plots','training-progress');

train(agent, env, trainOpts);

%% 8. DQN 选择最优投影向量
obs = reset(env);
action = getAction(agent, obs);
optimalProjection_DQN = projectionSet(action,:);

disp('DQN 选择的最优投影向量：');
disp(optimalProjection_DQN);


