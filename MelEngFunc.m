% 本函数实现论文方法《基于梅尔频率倒谱系数与短时能量的低信噪比语音端点检测》
% 柏顺，颜夕宏等．基于梅尔频率倒谱系数与短时能量的低信噪比语音端点检测．南京师大学报(自然科学版).
% https://kns.cnki.net/kcms/detail/32.1239.N.20210113.0953.004.html

function  Meleng=MelEngFunc(Filename)

[x_init,fs] = audioread(Filename);   % 读入数据文件

% 1、预处理：幅度归一化、分帧、加窗等预处理过程
%x=filter([1 -.99],1,x_init);        % 预加重
x=x_init;
N=length(x);   % 音频长度
time=(0:N-1)/fs;

%加窗分帧
wlen=513; inc=256;           % 给出帧长和帧移
xx=enframe(x,wlen,inc);
n2=fix(wlen/2)+1;   % 分帧。  %[y,yidx]=fra(wlen,inc,x);  每一帧的样本下标在yidx
fn=size(xx,1);    % 分帧长度
frameTime=frame2time(fn,wlen,inc,fs);   % 求出每帧对应的时间
t=(0:length(x)-1)/fs; % 计算数据时刻
Hwin=hamming(wlen);% 选择海明窗，第二个参数必须为奇数，每一帧窗口大小513
T = 1:length(x);

% 2、计算分帧能量
etemp=sum(xx'.^2);        % 求取短时平均能量
etemp=multimidfilter(etemp,3);
%etemp=etemp/max(etemp); 
mappedCe=mapminmax(etemp,0,1);% 能量幅值归一化

% 3、计算MFCC系数和梅尔比
IS=0.25; overlap=wlen-inc;    % 设置前导无呼吸长度
NIS=fix((IS*fs-wlen)/inc+1);   % 设置前导无声音段帧数
p=24;  %Mel滤波器的个数为p
[Cn1,Cn2]=mfcc_m(x,fs,p,wlen,inc);   % MFCC倒谱系数

%梅尔系数分量之和
mfcca=abs(Cn1(:,1))+abs(Cn1(:,2))+abs(Cn1(:,3));  % 第一分量+第二分量
mapMfcca=mapminmax(mfcca',0,1);% 能量幅值归一化
figure;
subplot 411;plot(time,x,'k');title('肺音波形');hold on;
subplot 412;plot(frameTime,Cn1(:,1),'k');title('MFCC系数第一分量');hold on;
subplot 413;plot(frameTime,Cn1(:,2),'k');title('MFCC系数第二分量');hold on;
subplot 414;plot(frameTime,Cn1(:,3),'k');title('MFCC系数第三分量');hold on;

% 梅尔能量比
ME=mapMfcca./mappedCe;   % 本文特征，三者求和
Meleng=mapminmax(ME,0,1);


