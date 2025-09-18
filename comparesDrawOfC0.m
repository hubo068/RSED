% This code implements the setting of C0 complexity and parameter gamma for four groups and eight parts of the chest
% by JIN ZHAN 
% Detect batch audio files and store results for comparison

clear; close all; clc;

% Select one subject's 10 breathing audio clips from each group and draw a graph
 xvalue=[0.1 0.2 0.3 0.4 0.5 0.6 0.8 1.0 1.2 1.5 1.8 2.0];
 yval_norm=[0.0502 0.1291 0.21 0.2984 0.3887 0.4822 0.6568 0.7913 0.8827 0.9527 0.9823 0.9932];
 yval_COPD=[0.0552 0.1622 0.2905 0.4081 0.5185 0.6104 0.7465 0.8294 0.8849 0.938 0.9652 0.9797];
 yval_XC=[0.1235 0.2951 0.4611 0.6037 0.7251 0.8151 0.9295 0.9814 0.992 1 1 1];
 yval_ZK=[0.2347 0.5392 0.7489 0.8719 0.9384 0.9724 0.9918 0.9987 1 1 1 1];
 figure; 
 plot(xvalue,yval_norm,'r-.+',xvalue,yval_COPD,'b--*',xvalue,yval_XC,'k:d',xvalue,yval_ZK,'c-p','LineWidth',1.5);  % 
 axis([0.0,2.0,0,1]);
 xlabel('Parameter ¦Ã'); ylabel('Improved C_{0} complexity');  
 %title('Changes of improved C_{0} complexity with parameter ¦Ã ');
 legend('Healthy person','COPD patients','Asthma patients','Bronchiectasis patients','Location','SouthEast');    
 
 %%
 yval_COPD1=[0.2728,0.3446,0.4587,0.9144,0.1918,0.2347,0.6454,0.5600];  % gma=0.3
 yval_COPD2=[0.5503,0.5630,0.6842,1,0.4217,0.3684,0.823,0.8245]; % gma=0.5
 yval_COPD3=[0.8744,0.8338,0.9110,1,0.7178,0.5751,0.9336,0.9769]; % gma=0.8
 yval_COPD4=[0.9658,0.91308,0.97258,1,0.829,0.7023,0.9815,1]; % gma=1.0
 
 yval_norm1=[0.1367,0.1092,0.1355,0.1687,0.2630,0.0766,0.2095,0.129]; % gma=0.3
 yval_norm2=[0.3341,0.2048,0.2547,0.3280,0.4677,0.1759,0.3658,0.2805]; % gma=0.5
 yval_norm3=[0.6393,0.381,0.4567,0.5822,0.7488,0.2957,0.5544,0.5114]; % gma=0.8
 yval_norm4=[0.7782,0.4966,0.5978,0.7176,0.8496,0.3701,0.6403,0.6499]; % gma=1.0
 
yval_XC1=[0.3267,0.324,0.2916,0.2163,0.5289,0.1716,0.5817,0.5105];% gma=0.3
yval_XC2= [0.679,0.6029,0.61959,0.37,0.85949,0.3086,0.8723,0.84243]; % gma=0.5
yval_XC3= [0.9443,0.8707,0.9123,0.6657,0.9878,0.5504,0.9926,0.9977]; % gma=0.8
yval_XC4= [0.9939,0.9449,0.9756,0.8217,1,0.7039,1,1]; % gma=1.0

yval_ZK1=[0.2158,0.2282,0.3183,0.3923,0.3146,0.2278,0.365,0.184];% gma=0.3
yval_ZK2=[0.3206,0.3634,0.4893,0.7292,0.5773,0.3587,0.6123,0.3831]; % gma=0.5
yval_ZK3=[0.4295,0.523,0.6445,0.9456,0.9022,0.5044,0.8585,0.69]; % gma=0.8
yval_ZK4=[0.4888,0.6208,0.7208,0.9936,0.9935,0.5765,0.9533,0.8392]; % gma=1.0

 figure; 
 plot(yval_norm1,'r-.+','LineWidth',1.5);hold on;plot(yval_COPD1,'b--*','LineWidth',1.5);hold on;
 plot(yval_XC1,'k:d','LineWidth',1.5);hold on;plot(yval_ZK1,'c-p','LineWidth',1.5);
  axis([1,8,0,1]);
 set(gca,'XTickLabel',{'P1','P2','P3','P4','P5','P6','P7','P8'})
 xlabel('¦Ã=0.3'); ylabel('Improved C_{0} complexity');  
 %title('Changes of improved C_{0} complexity in different chest locations');
 legend('Healthy person','COPD patients','Asthma patients','Bronchiectasis patients','Location','NorthEast');    

 figure; 
 plot(yval_norm2,'r-.+','LineWidth',1.5);hold on;plot(yval_COPD2,'b--*','LineWidth',1.5);hold on;
 plot(yval_XC2,'k:d','LineWidth',1.5);hold on;plot(yval_ZK2,'c-p','LineWidth',1.5);
  axis([1,8,0,1]);
 set(gca,'XTickLabel',{'P1','P2','P3','P4','P5','P6','P7','P8'})
 xlabel('¦Ã=0.5'); ylabel('Improved C_{0} complexity');  
 %title('Changes of improved C_{0} complexity in different chest locations');
 legend('Healthy person','COPD patients','Asthma patients','Bronchiectasis patients','Location','NorthEast');     
 
 figure; 
 plot(yval_norm3,'r-.+','LineWidth',1.5);hold on;plot(yval_COPD3,'b--*','LineWidth',1.5);hold on;
 plot(yval_XC3,'k:d','LineWidth',1.5);hold on;plot(yval_ZK3,'c-p','LineWidth',1.5);
  axis([1,8,0,1]);
 set(gca,'XTickLabel',{'P1','P2','P3','P4','P5','P6','P7','P8'})
 xlabel('¦Ã=0.8'); ylabel('Improved C_{0} complexity');  
 %title('Changes of improved C_{0} complexity in different chest locations');
 legend('Healthy person','COPD patients','Asthma patients','Bronchiectasis patients','Location','NorthEast');    
 
  figure; 
 plot(yval_norm4,'r-.+','LineWidth',1.5);hold on;plot(yval_COPD4,'b--*','LineWidth',1.5);hold on;
 plot(yval_XC4,'k:d','LineWidth',1.5);hold on;plot(yval_ZK4,'c-p','LineWidth',1.5);
  axis([1,8,0,1]);
 set(gca,'XTickLabel',{'P1','P2','P3','P4','P5','P6','P7','P8'})
 xlabel('¦Ã=1.0'); ylabel('Improved C_{0} complexity');  
 %title('Changes of improved C_{0} complexity in different chest locations');
 legend('Healthy person','COPD patients','Asthma patients','Bronchiectasis patients','Location','NorthEast');    
 