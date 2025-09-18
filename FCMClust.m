function [center,U,obj_fcn]=FCMClust(data,cluster_n,options)
if nargin~=2 && nargin~=3
    error('Too many or too few input arguments!');
end
data_n=size(data,1);
in_n=size(data,2);
default_options=[2;100;1e-5;1];
if nargin==2
    options=default_options;
else
    if length(options)<4
        tmp=default_options;
        tmp(1:length(options))=options;
        options=tmp;
    end
    nan_index=find(isnan(options)==1);
    options(nan_index)=default_options(nan_index);
    if options(1)<=1
        error('The exponent should be greater than 1!');
    end
end
expo=options(1);     
max_iter=options(2);       % 最大迭代次数
min_impro=options(3);      % 隶属度最小变化量，迭代终止条件
display=options(4);          %每次迭代是否输出信息标志
obj_fcn=zeros(max_iter,1);   %初始化输出参数
U=initfcm(cluster_n,data_n); %初始化模糊分配矩阵，使U满足列上相加为1
% 主循环
for i=1:max_iter
    % 在第k步循环中改变聚类中心center，和分配函数U的隶属度值
    [U,center,obj_fnc(i)]=stepfcm(data,U,cluster_n,expo);
    if display,
        fprintf('FCM:iteration count=%d, obj. fcn=%f\n',i,obj_fcn(i));
    end
    % 终止条件判别
    if i>1
        if abs(obj_fcn(i)-obj_fcn(i-1))<min_impro
            break;
        end
    end
end
iter_n=i;  %实际迭代次数
obj_fcn(iter_n+1:max_iter)=[];