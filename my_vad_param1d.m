function [ B,E ] = my_vad_param1d( dist,T1,T2,MAX_TRANSITION_FRAME_LENGTH,MIN_SPEECH_FRAME_LENGTH )
%function [ output_args ] = my_vad_param1d( dist,T1,T2,MAX_TRANSITION_FRAME_LENGTH,MIN_SPEECH_FRAME_LENGTH )
%   单参数的双门限检测函数
%
%   输入参数
%       dist：每一帧的距离度量
%       T1：低门限
%       T2：高门限
%       MAX_TRANSITION_FRAME_LENGTH：最大允许的过渡段的帧数
%       MIN_SPEECH_FRAME_LENGTH：所允许的最短的语音帧数
%   返回参数
%       B：端点所在帧序号。数组。
%       E：终点所在帧序号。数组。
%
%   版本：v1.0
%   作者：qcy 
%   时间：2016年11月4日12:58:51

if nargin < 5
   MIN_SPEECH_FRAME_LENGTH = 5;
end
if nargin < 4
    MAX_TRANSITION_FRAME_LENGTH = 8;
end


SILENCE = 0;
TRANSITION = 1;
SPEECH = 2;

state = SILENCE;
speech_counter = 0;
transition_counter = 0;

B = [];
E = [];

k_speech = 0; % 语音段序号

for k = 1 : length(dist)
    dist_k = dist(k);
    switch state
        case{SILENCE,TRANSITION} % 从静音、过渡来的
            if dist_k > T2 % 当前已经进入语音段的阈值
                state = SPEECH;
                speech_counter = speech_counter + 1;
                transition_counter = 0;
                k_speech = k_speech + 1;
                B(k_speech) = k;
            elseif dist_k > T1 % 仅在过渡段，语音还没有开始
                state = TRANSITION; 
                speech_counter = 0;
%                 speech_counter = speech_counter + 1;
%                 transition_counter = 0; 
            elseif dist_k < T1 % 还是静音段
                state = SILENCE;
                speech_counter = 0;
                transition_counter = 0;
            end
        case SPEECH % 从语音段来的
            
            % 【注意】 原来写的是>T2，但效果不是很好。T2要求太高了。
            %  通常要比T1小，语音才会真正结束。观察一下短时能量的图就知道了。
            if dist_k > T1   % 比低的门限高，就认为还在语音段。
                state = SPEECH;
                speech_counter = speech_counter + 1; % 语音段继续计数
                transition_counter = 0;
            else % 低于较低的T1门限，“似乎”进入静音段。
                transition_counter = transition_counter + 1;
                % 有可能是语音结束，可能是语音间停顿，有可能是突发噪声。下面验证。
                if transition_counter < MAX_TRANSITION_FRAME_LENGTH % 小于预定的语音中最长间隔、停顿
                    state = SPEECH; % 就还认为是语音段 --> 起到 “延音” 的作用
                    speech_counter = speech_counter + 1;
                    
                else % 如果停顿很长了，就可能是语音结束了。可不可能是“突发的噪声”呢？
                    if speech_counter < MIN_SPEECH_FRAME_LENGTH % 判断是语音结束还是噪声
                        state = SILENCE; % 噪声
                        speech_counter = 0;
                        transition_counter = 0;
                        if k_speech > 0 % 刚刚如果把噪声错误地当做起点了，
                            k_speech = k_speech - 1;
                            B = B(1:end-1); % 发现是突发的噪声，就把刚刚记录的起点从起点数组中去掉
                        end
                    elseif speech_counter > MIN_SPEECH_FRAME_LENGTH % 确实是语音，不是噪声
                        state = SILENCE; % 语音结束
                        speech_counter = 0;
                        transition_counter = 0;
                        E(k_speech) = k;
                    end
                end
            end
    end
end

if length(B)>length(E) % 好像，起点总会要么跟终点个数一样多，要么多一个
    % 最后一个终点没有找到，就把最后一帧当做终点。
    E(length(E)+1) = length(dist);
end