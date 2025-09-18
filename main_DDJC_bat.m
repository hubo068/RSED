% This code implements a respiratory endpoint detection algorithm based on C0 complexity and MFCC features
% by JIN ZHAN 
% Detect batch audio files and store results for comparison

clear; close all; clc;

% Batch load and read respiratory sound files
maindir='D:\labSounds\'; % file path
subdir=dir(maindir);     % Read multiple subfolders under the specified folder
len=length(subdir);

% The values of d: d=1 and d=2 are directory paths
% d=3 is the respiratory sound of COPD patients, d=4 is the healthy respiratory sound;
% d=5 is the respiratory sound of asthma patients, d=6 is the laryngeal respiratory sound;
% and d=7 is the bronchiectasis respiratory sound.
for d=4:4         % Here, d processes different types of respiratory sounds based on various values.      
    filepath1=fullfile(maindir,subdir(d).name,'*.wav');    % wav files
    filepath2=fullfile(maindir,subdir(d).name,'*.txt');    % Corresponding respiratory interval annotation file
    waves=dir(filepath1);    % The complete path used to store WAV files, such as D:\Documents\data\wav\canon\1.wav
    labels=dir(filepath2);   % The complete path used to store annotation files
    for j=1:length(waves)    
        filename=waves(j).name;
        wavepath=fullfile(maindir,subdir(d).name,waves(j).name);   
        labelpath=fullfile(maindir,subdir(d).name,labels(j).name);   
        [x_init,fs]=audioread(wavepath);%读取音频文件
        result(j).name=waves(j).name;
       %% 1. Preprocessing
        x=x_init;
        N=length(x);   % 音频长度
        time=(0:N-1)/fs;
        wlen=513; inc=256;         % Frame segmentation and Windowing
        xx=enframe(x,wlen,inc);
        n2=fix(wlen/2)+1;          % frame segmentation
        fn=size(xx,1);             % Frame length
        frameTime=frame2time(fn,wlen,inc,fs);  % The time corresponding to each frame
        t=(0:length(x)-1)/fs; 
        Hwin=hamming(wlen);         % Hamming window, the second parameter must be an odd number
        T = 1:length(x);

       %% 2. Calculate C0 complexity
        gma=0.5; 
        C0=[];
        for k=1:fn
          y = xx(k,:);
          s = y' .* hamming(wlen);  % Add Hanming Window
          t = abs(fft(s));          % Power spectrum
          tt = t.^2;                % Square value of power spectrum
          GN=sum(t.^2)/wlen;        % Mean square value of frequency
          U1=t;
          U1(U1<=gma*GN)=0;
          C0(k)=sum((t-U1).^2)/sum(t.^2);     % Obtain C0 complexity for frame segmentation
        end
        mappedC0=mapminmax(C0,0,1);         % Normalization

        %%  3. Calculate frame energy
        etemp=sum(xx'.^2);                  % Short time average energy
        etemp=multimidfilter(etemp,3);
        mappedCe=mapminmax(etemp,0,1);      % Normalization

        %% 4. Calculate MFCC coefficient and Mel complexity
        IS=0.25; overlap=wlen-inc;          % Set the leading no breathing length
        NIS=fix((IS*fs-wlen)/inc+1);        % Set the number of frames for the leading silent segment
        p=24;                               % The number of Mel filters
        [Cn1,Cn2]=mfcc_m(x,fs,p,wlen,inc);  % MFCC cepstral coefficient
        mfcca=abs(Cn1(:,2));                % Extract the second component of MFCC
        mapMfcca=mapminmax(mfcca',0,1);     % Normalization
        WC0E1=0.4*mapMfcca+0.4*mappedCe+0.2*mappedC0;    % Weighted sum of three features
        WC0E1=mapminmax(WC0E1,0,1);                      % Normalization
        
        %% 5. Detecting respiratory endpoints
        [center,U,obj_fcn]=FCMClust(WC0E1',2); % Using the fuzzy c-means clustering algorithm, divide into two categories
        % T1=1.1*max(center); T2=1-2.5*min(center);   % The optimal parameter settings for throat breathing sounds
        T1=1.0*max(center);                    % Small threshold
        T2=max((1-3.5*min(center)),0.35);      % Gate restrictions
        TH=max(T1,T2);                         % High threshold
        TL=min(T1,T2);                         % Low threshold
        MAX_TRANSITION_FRAME_LENGTH = 4;
        MIN_SPEECH_FRAME_LENGTH =2;
        [B,E] = my_vad_param1d( WC0E1,TL,TH,MAX_TRANSITION_FRAME_LENGTH,MIN_SPEECH_FRAME_LENGTH );    % our method
        [Be,Ee] = my_vad_param1d(mappedCe,TL,TH,MAX_TRANSITION_FRAME_LENGTH,MIN_SPEECH_FRAME_LENGTH );% enerage
        [Bc,Ec] = my_vad_param1d(mappedC0,TL,TH,MAX_TRANSITION_FRAME_LENGTH,MIN_SPEECH_FRAME_LENGTH );% C0 complexity
       
        % Detection results of Mel Energy Ratio Method (MFRE)[6]
        mfccb=abs(Cn1(:,1))+abs(Cn1(:,2))+abs(Cn1(:,3));  
        engMfcca=mapminmax(mfccb',0,1);
        ME=engMfcca./mappedCe;   
        Meleng=mapminmax(ME,0,1);
        [Bm,Em]=my_vad_param1d(Meleng,TL,TH,MAX_TRANSITION_FRAME_LENGTH,MIN_SPEECH_FRAME_LENGTH); % MFRE method [6]
        
       %% 6.Compare four methods and illustrate the results
        % 6.1 save data
        areaMFCC=[];                               
        for k=1 : length(Em)                           % Draw the starting and ending positions
            nx1= Bm(k);
            nx2 = Em(k);
            areaMFCC=union(areaMFCC,(nx1:1:nx2));      % Set endpoint interval
        end
        dlmwrite('areaMFCC.txt',areaMFCC,'precision','%10.0f');
        
        areaENG=[];
        for k=1 : length(Ee)                          
            nx1= Be(k);
            nx2 = Ee(k);
            areaENG=union(areaENG,(nx1:1:nx2));  
        end
        save areaENG.txt -ascii areaENG
        
        areaC0=[];
        for k=1 : length(Ec)                          
            nx1= Bc(k);
            nx2 = Ec(k);
            areaC0=union(areaC0,(nx1:1:nx2));  
        end
        save areaC0.txt -ascii areaC0
        
        areaOUR=[];
        for k=1 : length(E)                          
            nx1= B(k);
            nx2 = E(k);
            areaOUR=union(areaOUR,(nx1:1:nx2));  
        end
        save areaOUR.txt -ascii areaOUR
        
        % 6.2 Calculate the accuracy and precision of the detection results
        % Read in the annotated respiratory cycle time, inhalation start time, and exhalation end time
        label_data=load(labelpath);   
        lg=size(label_data,1);
        Bg=[];
        Eg=[];
        areaGT=[];
        for k=1:lg
            starttime=label_data(k,1);
            endtime=label_data(k,2);
            % Convert the annotated time into a short-term frame number for GrowTree (GT)
            startfn=round(((fs*starttime-512/2)/256)+1);  % Calculate the frame number where the inhalation starting point is located
            endfn=round(((fs*endtime-512/2)/256)+1);      % Calculate the frame number where the expiration endpoint is located
            Bg=[Bg startfn];  % Annotate the starting frame number of the data breathing cycle
            Eg=[Eg endfn];    % Annotate the frame number at the end of the respiratory cycle for data annotation
            areaGT=union(areaGT,(startfn:1:endfn));
        end
        areaTotalF=(1:1:fn)';
        
        % Read in the results of endpoint detection in this paper (frame number)
        areaOUR=load('areaOUR.txt');   
        our_TP=intersect(areaGT,areaOUR);  % The frame number of the true positive sample in the frame division
        our_TN=intersect(setdiff(areaTotalF,areaGT),setdiff(areaTotalF,areaOUR));  % The frame number of the truly identified negative sample
        our_FP=setdiff(areaOUR,our_TP);   % Frame number of pseudo positive samples
        our_FN=intersect(areaGT,setdiff(areaTotalF,areaOUR));  % Frame number of pseudo negative samples
        
        % Calculation accuracy: acc_our=correct frame rate/total frame rate
        result(j).Accr_our=(size(our_TP,1)+size(our_TN,1))/size(areaTotalF,1);
        Aprecise_our=size(our_TP,1)/(size(our_TP,1)+size(our_FP,1));  % Calculation accuracy
        ARcall_our=size(our_TP,1)/(size(our_TP,1)+size(our_FN,1));    % Calculate recall rate
        result(j).AF1_our=(2*Aprecise_our*ARcall_our)/(Aprecise_our+ARcall_our);  % Calculate F1
        result(j).Aprecise_our=Aprecise_our;
        result(j).ARcall_our=ARcall_our;

        %  Read in the results of endpoint detection based on MFCC (frame number)
        areaMFCC=load('areaMFCC.txt');  
        mfcc_TP=intersect(areaGT,areaMFCC);  
        mfcc_TN=intersect(setdiff(areaTotalF,areaGT),setdiff(areaTotalF,areaMFCC)); 
        mfcc_FP=setdiff(areaMFCC,mfcc_TP);  
        mfcc_FN=intersect(areaGT,setdiff(areaTotalF,areaMFCC));  
        result(j).Accr_mfcc=(size(mfcc_TP,1)+size(mfcc_TN,1))/size(areaTotalF,1);
        Aprecise_mfcc=size(mfcc_TP,1)/(size(mfcc_TP,1)+size(mfcc_FP,1));   % Calculation accuracy
        ARcall_mfcc=size(mfcc_TP,1)/(size(mfcc_TP,1)+size(mfcc_FN,1));     % Calculate recall rate
        result(j).AF1_mfcc=2*Aprecise_mfcc*ARcall_mfcc/(Aprecise_mfcc+ARcall_mfcc);    % Calculate F1
        result(j).Aprecise_mfcc=Aprecise_mfcc;
        result(j).ARcall_mfcc=ARcall_mfcc;       

        % Read in the results of endpoint detection based on frame energy
        areaENG=load('areaENG.txt');  
        eng_TP=intersect(areaGT,areaENG);  
        eng_TN=intersect(setdiff(areaTotalF,areaGT),setdiff(areaTotalF,areaENG));  
        eng_FP=setdiff(areaENG,eng_TP);  
        eng_FN=intersect(areaGT,setdiff(areaTotalF,areaENG));       
        result(j).Accr_eng=(size(eng_TP,1)+size(eng_TN,1))/size(areaTotalF,1);   
        Aprecise_eng=size(eng_TP,1)/(size(eng_TP,1)+size(eng_FP,1));              % Calculation accuracy
        ARcall_eng=size(eng_TP,1)/(size(eng_TP,1)+size(eng_FN,1));                % Calculate recall rate
        result(j).AF1_eng=2*Aprecise_eng*ARcall_eng/(Aprecise_eng+ARcall_eng);    % Calculate F1
        result(j).Aprecise_eng=Aprecise_eng;
        result(j).ARcall_eng=ARcall_eng;  

        % Read in the results of endpoint detection based on C0 complexity
        areaC0=load('areaC0.txt');   
        C0_TP=intersect(areaGT,areaC0);  
        C0_TN=intersect(setdiff(areaTotalF,areaGT),setdiff(areaTotalF,areaC0));  
        C0_FP=setdiff(areaC0,C0_TP);   
        C0_FN=intersect(areaGT,setdiff(areaTotalF,areaC0));        
        result(j).Accr_C0=(size(C0_TP,1)+size(C0_TN,1))/size(areaTotalF,1);       
        Aprecise_C0=size(C0_TP,1)/(size(C0_TP,1)+size(C0_FP,1));                  % Calculation accuracy        
        ARcall_C0=size(C0_TP,1)/(size(C0_TP,1)+size(C0_FN,1));                    % Calculate recall rate
        result(j).AF1_C0=2*Aprecise_C0*ARcall_C0/(Aprecise_C0+ARcall_C0);         % Calculate F1
        result(j).Aprecise_C0=Aprecise_C0;
        result(j).ARcall_C0=ARcall_C0;  
   
    end
end


