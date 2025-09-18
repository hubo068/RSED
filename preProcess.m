% 批量处理音频的预加重
% 选定一个目录，把目录里的所有音频文件进行预加重，再存储到另一个目录中

clear; close all; clc;
% 批量装载并读入语音
%maindir='D:\工程实验\201711心肺音去噪算法\肺音MFCC特征提取\实验数据\联智提供数据\data-20210929-101632\健康组\'; %指定文件路径
% filepath=fullfile(maindir,'*.wav');    % 指定wav文件
% waves=dir(filepath); 
% for j=1:length(waves) 
%      filename=waves(j).name;
%      wavepath=fullfile(maindir,waves(j).name);   
%      [x_init,fs]=audioread(wavepath);%读取音频文件 
%      
%      x=filter([1 -.99],1,x_init);        % 预加重
% 
% %N=length(x_init);   % 音频长度
% %time=(0:N-1)/fs;
% %figure;subplot 211;plot(time,x_init,'k');
% %subplot 212;plot(time,x,'k');
%     outfilename=fullfile('D:\工程实验\201711心肺音去噪算法\肺音MFCC特征提取\实验数据\联智提供数据\健康-预处理\',waves(j).name);
%     audiowrite(outfilename,x,fs);
% 
% end

%批量处理有二级目录的音频文件
maindir='D:\工程实验\201711心肺音去噪算法\肺音MFCC特征提取\实验数据\202110李医生提供正常者音频\wav文件\'; % 读取一级目录
%读取二级目录
subdir=dir(maindir);%读取该指定文件夹下的多个子文件夹
len=length(subdir);
for i=3:len
    filepath=fullfile(maindir,subdir(i).name,'*.wav'); 
    waves=dir(filepath); 
    for j=1:length(waves) 
        filename=waves(j).name;
        wavepath=fullfile(maindir,subdir(i).name,waves(j).name);   
        [x_init,fs]=audioread(wavepath);%读取音频文件      
        x=filter([1 -.99],1,x_init);        % 预加重
        outname=[subdir(i).name(26:end),'_',waves(j).name];
        outfilename=fullfile('D:\工程实验\201711心肺音去噪算法\肺音MFCC特征提取\实验数据\202110李医生提供正常者音频\预处理\',outname);
        audiowrite(outfilename,x,fs);
    end 
end    


