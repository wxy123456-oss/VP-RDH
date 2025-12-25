clc;
clear all;

for i=1:10
tic
% for qq=1:11
% [fn,pn]=uigetfile({'*.bmp','bmp file(*.bmp)'},'选择一个图像');%%fn：文件名，pn：文件所在路径
% orig=imread(strcat(pn,fn));%读取图片
orig=imread('1.bmp');%读取图片
TestI=double(orig);
[row,col]=size(TestI); 
x=double(TestI);
AA=double(TestI);
%% 构造四维向量; 
A = [-1 1];
index = 1;
for ii = 1:2
    for jj = 1:2
        for kk = 1:2
            for mm = 1:2
                vectors(index,:) = [A(ii) A(jj) A(kk) A(mm)];
                index = index + 1;
            end
        end
    end
end

%% 寻找16个向量中嵌入嵌入最多的向量，使用该向量进行投影
%  %% 2×2选取四个像素；1×4？4×1？不同角度的四个像素，哪种选取最优？

VS=[];
number=[];
for k=1:16;
    for i=1:2:row
        for j=1:2:col
            VS((i+1)/2,(j+1)/2)=sum(sum([AA(i,j),AA(i,j+1),AA(i+1,j),AA(i+1,j+1)]*vectors(k,:)'));
        end
    end
    num=0;
    [row1,col1]=size(VS);
    lm=zeros(row1,col1);
    for i=1:row1
        for j=1:col1
            if abs(VS(i,j))<4
                lm(i,j)=1;
                num=num+1;
            end
        end
    end
    number=[number,num];
end

%% 选择最优的向量得到的矩阵，用于嵌入时的判别语句
[X,Y]=max(number);
Sel_vector=vectors(Y,:);
for i=1:2:row
    for j=1:2:col
        VS((i+1)/2,(j+1)/2)=sum(sum([AA(i,j),AA(i,j+1),AA(i+1,j),AA(i+1,j+1)]*Sel_vector'));
    end
end

%% 构建水印向量
Neg_vector=-vectors(Y,:);
msg=randint(X,1,[0,1]);
base1=Sel_vector'; 
base0=Neg_vector';
msgw=[];  %构成的水印序列
for i=1:length(msg)
    if msg(i,1)==1
        msgw=[msgw,base1];
    else
        msgw=[msgw,base0];
    end
end

%% 嵌入数据
BB=AA;
numw=0;%用做记录嵌入水印的计数器
for i=1:2:row
    for j=1:2:col
        if abs(VS((i+1)/2,(j+1)/2))<4%判断是否满足条件，若满足条件，则嵌入数据，并用numw计数，构造定位图lm！
            numw=numw+1;
            SS=[BB(i,j),BB(i,j+1),BB(i+1,j),BB(i+1,j+1)]+msgw(:,numw)';
            BB(i,j)=SS(1);
            BB(i,j+1)=SS(2);
            BB(i+1,j)=SS(3);
            BB(i+1,j+1)=SS(4);
        end
        if VS((i+1)/2,(j+1)/2)>=4
            BB(i,j)=BB(i,j)+Sel_vector(1);
            BB(i,j+1)=BB(i,j+1)+Sel_vector(2);
            BB(i+1,j)=BB(i+1,j)+Sel_vector(3);
            BB(i+1,j+1)=BB(i+1,j+1)+Sel_vector(4);
        end
        if VS((i+1)/2,(j+1)/2)<=-4
            BB(i,j)=BB(i,j)-Sel_vector(1);
            BB(i,j+1)=BB(i,j+1)-Sel_vector(2);
            BB(i+1,j)=BB(i+1,j)-Sel_vector(3);
            BB(i+1,j+1)=BB(i+1,j+1)-Sel_vector(4);
        end 
    end
end

%% 提取信息
CC=BB;
wmnum=0;% wmnum是watermark number的缩写
wme=[]; % 提取的水印的矩阵，应该和前面的矩阵msg内容一致；
for i=1:2:row
    for j=1:2:col
        wm=[BB(i,j),BB(i,j+1),BB(i+1,j),BB(i+1,j+1)]*Sel_vector';
        if wm>0 && wm<8
            wmnum=wmnum+1;
            wme(wmnum)=1;
            BB(i,j)=BB(i,j)-Sel_vector(1);
            BB(i,j+1)=BB(i,j+1)-Sel_vector(2);
            BB(i+1,j)=BB(i+1,j)-Sel_vector(3);
            BB(i+1,j+1)=BB(i+1,j+1)-Sel_vector(4);
        end
        if wm<0 && wm>-8        
            wmnum=wmnum+1;%确认嵌入信息能够提取时，提取水印计数器加1；
            wme(wmnum)=0;
            BB(i,j)=BB(i,j)+Sel_vector(1);
            BB(i,j+1)=BB(i,j+1)+Sel_vector(2);
            BB(i+1,j)=BB(i+1,j)+Sel_vector(3);
            BB(i+1,j+1)=BB(i+1,j+1)+Sel_vector(4);  
        end
         if  wm<=-8
            BB(i,j)=BB(i,j)+Sel_vector(1);
            BB(i,j+1)=BB(i,j+1)+Sel_vector(2);
            BB(i+1,j)=BB(i+1,j)+Sel_vector(3);
            BB(i+1,j+1)=BB(i+1,j+1)+Sel_vector(4);  
         end
         if  wm>=8
            BB(i,j)=BB(i,j)-Sel_vector(1);
            BB(i,j+1)=BB(i,j+1)-Sel_vector(2);
            BB(i+1,j)=BB(i+1,j)-Sel_vector(3);
            BB(i+1,j+1)=BB(i+1,j+1)-Sel_vector(4);
         end 
    end
end

%% PSNR和MSE
diff=sum(sum(abs(double(wme'-msg(1:wmnum))))); %嵌入与提取的数据一致性检验
similar=1-sum(sum(AA-BB));  %表明嵌入后能够恢复原图
V=CC;  %x为修改后的图像
D=TestI-V;
MSE=sum(D(:).*D(:))/prod(size(TestI));% 均方差计算
PSNR=10*log10(255^2/MSE); %PSNR值的求算
BPP=(length(wme))/(row*col); %bpp
% k=num2str(qq);
% cellnamesA=['A',k];
% cellnamesB=['B',k];
% cellnamesC=['C',k];
% xlswrite ('Pro_pixels',X,1,cellnamesA);
% xlswrite ('Pro_pixels',BPP,1,cellnamesB);
% xlswrite ('Pro_pixels',PSNR,1,cellnamesC);
% end 
toc
end