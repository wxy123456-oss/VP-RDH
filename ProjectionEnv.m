classdef ProjectionEnv < rl.env.MATLABEnvironment

    properties
        Blocks            % [N × 4] 所有 2×2 原始向量
        ProjectionSet     % [16 × 4]
    end

    properties(Access = protected)
        IsDone = false
    end

    methods
        function this = ProjectionEnv(blocks, projectionSet)

            % 状态：图像全局统计特征
            ObservationInfo = rlNumericSpec([3 1]);
            ObservationInfo.Name = "imageFeature";

            % 动作：选择一个投影向量
            ActionInfo = rlFiniteSetSpec(1:size(projectionSet,1));
            ActionInfo.Name = "projectionIndex";

            this = this@rl.env.MATLABEnvironment(ObservationInfo, ActionInfo);

            this.Blocks = blocks;
            this.ProjectionSet = projectionSet;
        end

        function [obs, reward, isDone, log] = step(this, action)

            p = this.ProjectionSet(action,:);
            pp = dot(p,p);

            % 内积判定，统计可嵌入 bit 数
            innerProd = this.Blocks * p';
            reward = sum(innerProd < pp);

            isDone = true;
            this.IsDone = true;

            obs = getObservation(this);
            log = [];
        end

        function obs = reset(this)
            obs = getObservation(this);
            this.IsDone = false;
        end
    end

    methods(Access = private)
        function obs = getObservation(this)
            % 全局状态特征（稳定、低维）
            obs = [
                mean(this.Blocks(:));
                var(this.Blocks(:));
                mean(vecnorm(this.Blocks,2,2))
            ];
        end
    end
end
