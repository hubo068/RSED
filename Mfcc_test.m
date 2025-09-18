% 输入样本为随机抽取的整段呼吸音频，含多个呼吸周期
% 输入：x1是哮鸣音1，x2是哮鸣音2，x3是正常呼吸音
% 输出：x1和x2的Mfcc特征分布图，x1和x3的Mfcc特征分布图

clear all;clc;close all;
[x1,fs] = audioread('C:\work\Experiments\mycodes\201711心肺音去噪算法\samples\心肺音机器训练素材库\异常音\哮鸣音-00039右上肺.wav'); %读入音频
x2 = audioread('C:\work\Experiments\mycodes\201711心肺音去噪算法\samples\心肺音机器训练素材库\异常音\哮鸣音-00040左上肺.wav'); %读入音频
x3 = audioread('C:\work\Experiments\mycodes\201711心肺音去噪算法\samples\心肺音机器训练素材库\正常音频\Z008\左上.wav'); 

wlen=512;
inc=256;
x1=x1/max(abs(x1));
x2=x2/max(abs(x2));
x3=x3/max(abs(x3));
[Dcep12,Ccep1,Ccep2]=mel_dist(x1,x2,fs,16,wlen,inc);
figure(1)
plot(Ccep1(3,:),Ccep2(3,:),'k+');hold on
plot(Ccep1(7,:),Ccep2(7,:),'kx');
plot(Ccep1(12,:),Ccep2(12,:),'k^');
plot(Ccep1(16,:),Ccep2(16,:),'kh');
legend('第3帧','第7帧','第12帧','第16帧');
xlabel('哮鸣音右上');ylabel('哮鸣音左中');
axis([-12 12 -12 12]);
line([-12 12],[-12 12],'color','k','linestyle','--');
title('/哮鸣音右上/与/哮鸣音左中/之间的MFCC参数比较');

[Dcep13,Ccep1,Ccep2]=mel_dist(x1,x3,fs,16,wlen,inc);
figure(2)
plot(Ccep1(3,:),Ccep2(3,:),'k+');hold on
plot(Ccep1(7,:),Ccep2(7,:),'kx');
plot(Ccep1(12,:),Ccep2(12,:),'k^');
plot(Ccep1(16,:),Ccep2(16,:),'kh');
legend('第3帧','第7帧','第12帧','第16帧');
xlabel('哮鸣音右上');ylabel('正常音右中');
axis([-12 12 -12 12]);
line([-12 12],[-12 12],'color','k','linestyle','--');
title('/哮鸣音右上/与/正常音右中/之间的MFCC参数比较')

[Dcep23,Ccep1,Ccep2]=mel_dist(x2,x3,fs,16,wlen,inc);
figure(3)
plot(Ccep1(3,:),Ccep2(3,:),'k+');hold on
plot(Ccep1(7,:),Ccep2(7,:),'kx');
plot(Ccep1(12,:),Ccep2(12,:),'k^');
plot(Ccep1(16,:),Ccep2(16,:),'kh');
legend('第3帧','第7帧','第12帧','第16帧');
xlabel('哮鸣音左中');ylabel('正常音右中');
axis([-12 12 -12 12]);
line([-12 12],[-12 12],'color','k','linestyle','--');
title('/哮鸣音左中/与/正常音右中/之间的MFCC参数比较')