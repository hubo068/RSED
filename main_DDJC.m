% This code implements a breathing endpoint detection algorithm based on C0 complexity and MFCC features
% by JIN ZHAN 

clear; close all; clc;

% Load and import a respiratory sound file
[filename, pathname] = uigetfile( ...
{'*.wav;*.mp3;*.mp4;*.m4a;','声音文件 (*.wav;*.mp3;*.mp4;*.m4a)';}, '选择序列声音A');
if isequal(filename, 0)     %File does not exist
    return;
end
FileFullname1=strcat(pathname,filename); 
[x_init,fs] = audioread(FileFullname1);   % Read the file

%% 1. Preprocessing
x=x_init;
N=length(x);   
time=(0:N-1)/fs;

% Frame segmentation and Windowing
wlen=513; inc=256;              % Frame length and frame shift
xx=enframe(x,wlen,inc);
n2=fix(wlen/2)+1;               % frame segmentation
fn=size(xx,1);                  % Frame length
frameTime=frame2time(fn,wlen,inc,fs);   % The time corresponding to each frame
t=(0:length(x)-1)/fs;
Hwin=hamming(wlen);    % Hamming window, the second parameter must be an odd number
T = 1:length(x);

%% 2. Calculate C0 complexity
gma=0.5; 
for i=1:fn
  y = xx(i,:);
  s = y' .* hamming(wlen);         % Add Hanming Window
  t = abs(fft(s));                 % Power spectrum
  tt = t.^2;                       % Square value of power spectrum
  GN=sum(t.^2)/wlen;               % Mean square value of frequency
  U1=t;
  U1(U1<=gma*GN)=0;
  C0(i)=sum((t-U1).^2)/sum(t.^2);  % Obtain C0 complexity for frame segmentation
end
mappedC0=mapminmax(C0,0,1);        % Normalization

%% 3. Calculate frame energy
etemp=sum(xx'.^2);                 % Short time average energy
etemp=multimidfilter(etemp,3);
mappedCe=mapminmax(etemp,0,1);     % Normalization

%% 4. Calculate MFCC coefficient and Mel complexity
IS=0.25; overlap=wlen-inc;                 % Set the leading no breathing length
NIS=fix((IS*fs-wlen)/inc+1);                % Set the number of frames for the leading silent segment
p=24;                                                     % The number of Mel filters
[Cn1,Cn2]=mfcc_m(x,fs,p,wlen,inc);    % MFCC cepstral coefficients
mfcc2=Cn1(:,2);                                     % Extract the second component of MFCC
maxv=max(mfcc2);
mfcc2=mfcc2-maxv;                               % Move downwards
mfcca=abs(mfcc2);                                
mapMfcca=mapminmax(mfcca',0,1);                 % Normalization
WC0E1=0.4*mapMfcca+0.3*mappedCe+0.3*mappedC0;   % Weighted sum of three features
WC0E1=mapminmax(WC0E1,0,1);                     % Normalization

%% 5.Detection results of Mel Energy Ratio Method (MFRE)[6]
mfcc1=Cn1(:,1)
mfcc3=Cn1(:,3);
maxv=max(mfcc3);
mfcc3=mfcc3-maxv;  
mfccc=abs(mfcc3);  
mfre1=mfcc1+mfcca+mfccc;
mappedCmfre=mapminmax(mfre1',0,1);    % Normalization
means=mean(mappedCe);  % When energy=0, replace it with the average value to prevent the divisor from being zero
mappedCe(find(mappedCe==0))=means;
mfre=mappedCmfre./mappedCe;

%% 6.Draw feature processing maps for different methods
figure;
subplot 511;plot(time,x,'k');title('Sound waveform');hold on;
ylabel('Amplitude');axis([0 max(time) -inf,inf]);
subplot 512;plot(frameTime,mfre,'k');title('MFRE features [6]');hold on;
%subplot 512;plot(frameTime,mapMfcca,'k');title('The second coefficient of MFCC');hold on;
ylabel('Values');axis([0 max(time),-inf,inf]);
subplot 513;plot(frameTime,mappedCe,'k');title('Short-time energy features');hold on;
ylabel('Values');axis([0 max(time),-inf,inf]);
subplot 514;plot(frameTime,mappedC0,'k');title('Improved C_{0} complexity features [10]');hold on;
ylabel('Values');axis([0 max(time),-inf,inf]);
subplot 515;plot(frameTime,WC0E1,'k');title('Our MECs features');hold on;
ylabel('Values');axis([0 max(time),-inf,inf]);

%% 7.Call single parameter dual threshold endpoint detection method
[center,U,obj_fcn]=FCMClust(WC0E1',2);  % Using the fuzzy c-means clustering algorithm, divide into two categories
T1=1.0*max(center);                  % Small threshold
T2=max((1-3.5*min(center)),0.2);     % Gate restrictions. Suitable for chest breathing sounds.
%T2=max((1-3.5*min(center)),0.35);   % Gate restrictions. Suitable for throat breathing sounds.
TH=max(T1,T2);                       % High threshold
TL=min(T1,T2);                       % Low threshold

MAX_TRANSITION_FRAME_LENGTH = 4;
MIN_SPEECH_FRAME_LENGTH =2;
[B,E] = my_vad_param1d( WC0E1,TL,TH,MAX_TRANSITION_FRAME_LENGTH,MIN_SPEECH_FRAME_LENGTH );       % our method
[Be,Ee] = my_vad_param1d(mappedCe,TL,TH,MAX_TRANSITION_FRAME_LENGTH,MIN_SPEECH_FRAME_LENGTH );   % enerage
[Bc,Ec] = my_vad_param1d(mappedC0,TL,TH,MAX_TRANSITION_FRAME_LENGTH,MIN_SPEECH_FRAME_LENGTH );   % C0 complexity
[Bm,Em]=my_vad_param1d(mfre,TL,TH,MAX_TRANSITION_FRAME_LENGTH,MIN_SPEECH_FRAME_LENGTH);          % MFRE method [6]

%% 8.Draw the results
figure;
subplot 512;plot(time,x,'k');title('Results dectected by MFRE [6]');hold on;  %MFRE方法的检测结果
ylabel('Amplitude');axis([0 max(time),-inf,inf]);
areaMFCC=[];
for k=1 : length(Em)                            % Draw the starting and ending positions
    nx1= Bm(k);
    nx2 = Em(k);
    areaMFCC=union(areaMFCC,(nx1:1:nx2));        % Set endpoint interval
    line([frameTime(nx1) frameTime(nx1)],[-0.2 0.2],'color','m','LineStyle','-','LineWidth',1.5);
    line([frameTime(nx2) frameTime(nx2)],[-0.2 0.2],'color','m','LineStyle','--','LineWidth',1.5);
end
dlmwrite('areaMFCC.txt',areaMFCC,'precision','%10.0f');

subplot 513;plot(time,x,'k');title('Results dectected by short-time enerngy');hold on; 
ylabel('Amplitude');axis([0 max(time) -inf,inf]);
areaENG=[];
for k=1 : length(Ee)                          
    nx1= Be(k);
    nx2 = Ee(k);
    areaENG=union(areaENG,(nx1:1:nx2)); 
    line([frameTime(nx1) frameTime(nx1)],[-0.2 0.2],'color','b','LineStyle','-','LineWidth',1.5);
    line([frameTime(nx2) frameTime(nx2)],[-0.2 0.2],'color','b','LineStyle','--','LineWidth',1.5);
end
save areaENG.txt -ascii areaENG

subplot 514;plot(time,x,'k');title('Results dectected by improved C_{0} complexity [10]');hold on;  
ylabel('Amplitude');axis([0 max(time) -inf,inf]);
areaC0=[];
for k=1 : length(Ec)                           
    nx1= Bc(k);
    nx2 = Ec(k);
    areaC0=union(areaC0,(nx1:1:nx2)); 
    line([frameTime(nx1) frameTime(nx1)],[-0.2 0.2],'color','c','LineStyle','-','LineWidth',1.5);
    line([frameTime(nx2) frameTime(nx2)],[-0.2 0.2],'color','c','LineStyle','--','LineWidth',1.5);
end
save areaC0.txt -ascii areaC0

subplot 515;plot(time,x,'k');title('Our results');hold on;
ylabel('Amplitude');axis([0 max(time) -inf,inf]);
areaOUR=[];
for k=1 : length(E)                           
    nx1= B(k);
    nx2 = E(k);
    areaOUR=union(areaOUR,(nx1:1:nx2)); 
    line([frameTime(nx1) frameTime(nx1)],[-0.2 0.2],'color','r','LineStyle','-','LineWidth',1.5);
    line([frameTime(nx2) frameTime(nx2)],[-0.2 0.2],'color','r','LineStyle','--','LineWidth',1.5);
end
save areaOUR.txt -ascii areaOUR

%% 9.Calculate the accuracy and precision of the detection results
cell_str = strsplit(filename,'.'); 
smap_name = cell_str{1,1};
label_filename = strcat(pathname,smap_name, '.txt');     % Respiratory cycle annotation file
label_data=load(label_filename);   % Read in the annotated respiratory cycle time, inhalation start time, and exhalation end time
lg=size(label_data,1);
Bg=[];
Eg=[];
areaGT=[];
for i=1:lg
    starttime=label_data(i,1);
    endtime=label_data(i,2);
    % Convert the annotated time into a short-term frame number for GrowTree (GT)
    startfn=round(((fs*starttime-512/2)/256)+1);  % Calculate the frame number where the inhalation starting point is located
    endfn=round(((fs*endtime-512/2)/256)+1);      % Calculate the frame number where the expiration endpoint is located
    Bg=[Bg startfn];  % Annotate the starting frame number of the data breathing cycle
    Eg=[Eg endfn];    % Annotate the frame number at the end of the respiratory cycle for data annotation
    areaGT=union(areaGT,(startfn:1:endfn));
end


% Draw the endpoints of the annotated breathing cycle
subplot 511;plot(time,x,'k');title('Labeled groundtruth');hold on;   
ylabel('Amplitude');axis([0 max(time) -0.2 0.2]);
for k=1 : length(Eg)                          
    nx1 = Bg(k);
    nx2 = Eg(k);
    line([frameTime(nx1) frameTime(nx1)],[-0.2 0.2],'color','g','LineStyle','-','LineWidth',1.5);
    line([frameTime(nx2) frameTime(nx2)],[-0.2 0.2],'color','g','LineStyle','--','LineWidth',1.5);
end

areaTotalF=(1:1:fn)';
% Read in the results of endpoint detection in this article (frame number)
areaOUR=load('areaOUR.txt');  
our_TP=intersect(areaGT,areaOUR);  % The frame number of the true positive sample in the frame division
our_TN=intersect(setdiff(areaTotalF,areaGT),setdiff(areaTotalF,areaOUR));  % The frame number of the truly identified negative sample
our_FP=setdiff(areaOUR,our_TP);   % Frame number of pseudo positive samples
our_FN=intersect(areaGT,setdiff(areaTotalF,areaOUR));  % Frame number of pseudo negative samples

% Calculation accuracy: acc_our=correct frame rate/total frame rate
Accu_our=(size(our_TP,1)+size(our_TN,1))/size(areaTotalF,1);
AP_our=size(our_TP,1)/(size(our_TP,1)+size(our_FP,1));  % Calculation accuracy
AR_our=size(our_TP,1)/(size(our_TP,1)+size(our_FN,1));  % Calculate recall rate
AF1_our=2*AP_our*AR_our/(AP_our+AR_our);                % Calculate F1

%  Read in the results of endpoint detection based on MFCC (frame number)areaMFCC=load('areaMFCC.txt');   
mfcc_TP=intersect(areaGT,areaMFCC);  
mfcc_TN=intersect(setdiff(areaTotalF,areaGT),setdiff(areaTotalF,areaMFCC));  
mfcc_FP=setdiff(areaMFCC,mfcc_TP);  
mfcc_FN=intersect(areaGT,setdiff(areaTotalF,areaMFCC)); 
Accu_mfcc=(size(mfcc_TP,1)+size(mfcc_TN,1))/size(areaTotalF,1);
AP_mfcc=size(mfcc_TP,1)/(size(mfcc_TP,1)+size(mfcc_FP,1));
AR_mfcc=size(mfcc_TP,1)/(size(mfcc_TP,1)+size(mfcc_FN,1));
AF1_mfcc=2*AP_mfcc*AR_mfcc/(AP_mfcc+AR_mfcc);

% Read in the results of endpoint detection based on frame energy
areaENG=load('areaENG.txt');   
eng_TP=intersect(areaGT,areaENG);  
eng_TN=intersect(setdiff(areaTotalF,areaGT),setdiff(areaTotalF,areaENG));  
eng_FP=setdiff(areaENG,eng_TP);   
eng_FN=intersect(areaGT,setdiff(areaTotalF,areaENG)); 
Accr_eng=(size(eng_TP,1)+size(eng_TN,1))/size(areaTotalF,1);
AP_eng=size(eng_TP,1)/(size(eng_TP,1)+size(eng_FP,1));
AR_eng=size(eng_TP,1)/(size(eng_TP,1)+size(eng_FN,1));
AF1_eng=2*AP_eng*AR_eng/(AP_eng+AR_eng);

% Read in the results of endpoint detection based on C0 complexity
areaC0=load('areaC0.txt');   
C0_TP=intersect(areaGT,areaC0); 
C0_TN=intersect(setdiff(areaTotalF,areaGT),setdiff(areaTotalF,areaC0)); 
C0_FP=setdiff(areaC0,C0_TP);   
C0_FN=intersect(areaGT,setdiff(areaTotalF,areaC0));  
Accr_C0=(size(C0_TP,1)+size(C0_TN,1))/size(areaTotalF,1);
AP_C0=size(C0_TP,1)/(size(C0_TP,1)+size(C0_FP,1));
AR_C0=size(C0_TP,1)/(size(C0_TP,1)+size(C0_FN,1));
AF1_C0=2*AP_C0*AR_C0/(AP_C0+AR_C0);

% Count the number of intervals and the correct number of frames
ACframes=[size(areaGT,1),size(mfcc_TP,1),size(C0_TP,1),size(eng_TP,1),size(our_TP,1)];

Anumbers=[length(Bg),length(Bm),length(Bc),length(Be),length(B)];
