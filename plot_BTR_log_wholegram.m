function plot_BTR_log_wholegram(btr_energy,b_axis,t_axis)

% Filename:         plot_MUSIC_gram.m
% Author:           D.R.Ohm   
% Software:         Matlab R2020b
% Rev.Date:         Sept.26,2005; Mar.1,2021
%
% btr       a two-dimensional array of Energy values from Array_BTR.m 
%           arranged by time bins vs bearing values 
% Fs        Sampling rate in samples per second (Hz)
% seg_size
% overlap   the overlap between analysis center times, in number of
%           samples (use same value as entered in the 
%
%==========================================================================

%-Compute magnitude and log for tf grams
ep = 1.0e-16;
gram = btr_energy;
[n_rows,n_cols]=size(gram);

gps_aval = input('Is GPS data available? (1-Yes, 0-No) ');
if gps_aval==1
    [filename,pathname] = uigetfile('*.mat','Select data to load');
    load([pathname filename])
end

%-Compute magnitude and log ranges for gram plots
max_gram        = max(max(abs(gram)));
log_gram        = 10*log10(abs(gram)/max_gram);
dB_top          = input('Enter top range in dB (example: 0): ');
dB_bottom       = input('Enter bottom range in dB (example: 65): ');
vec             = find(log_gram < (-dB_bottom));
log_gram(vec)   = -dB_bottom*ones(size(vec));
vec             = find(log_gram > (-dB_top));
log_gram(vec)   = -dB_top*ones(size(vec));
selection = 1;%input('Enter 0 for gray scale, 1 for color scale: ');

figure('PaperOrientation','portrait',...
              'PaperPosition',[1.1,1,6.5,9],...
              'Position',[10,10,820,620],...
              'Units','pixel');   
         
bmax = max(b_axis);
tmax = t_axis(end);                      % max time in seconds (or time_unit used)

axwidth = .78;  
axes('Position',[.11,.95,axwidth,1],...
                'Units','normalized',...
                'Visible','off');
            
text('Position',[.5,0],...
                  'Units','normalized',...
                  'FontSize',[16],...
                  'HorizontalAlignment','center',...
                  'VerticalAlignment','bottom',...
                  'String','LOG BEARING - VS - TIME GRAM');
              
%-Bearing gram 2D plot
axbottom = .15;
axheight = .79;
ax1 = axes('Position',[.11,axbottom,axwidth,axheight],...
           'Units','normalized',...
           'FontSize',[14],...
           'Box','on',...
           'TickDir','out',...
           'NextPlot','add',...
           'XGrid','off',...
           'XLim',[0,tmax],...
           'YLim',[-bmax,bmax]);

if selection == 0
    colormap(gray(256));
else
    map = hsv(329);
    colormap(map(256:-1:1,:));
end
set(ax1,'FontSize',[10])
xlabel('Center Time of Analysis Window  (sec)')
ylabel('Bearing (degrees)')
imagesc(t_axis,b_axis,log_gram)
if gps_aval==1
    hold on
    plot(t11,doa11,'*b','LineWidth', 1.2)
    names = {'vehicle 1'};
    if exist('t21','var')
        plot(t21,doa21,'*k','LineWidth', 1.2)
        names{2} = 'vehicle 2';
    end
    hold off
    legend(names)
end


%-Color bar legend on left bottom
ax5 = axes('Position',[.02,.07,.15,.03],...
           'Units','normalized',...
           'Box','on',...
           'NextPlot','add',...
           'FontSize',[10],...
           'YLim',[1,2],...
           'TickDir','out',...
           'YTickLabelMode','manual',...
           'YTickLabel',[],...
           'XLim',[-dB_bottom,-dB_top]);
vec = (-dB_bottom:-dB_top)';
barr = [vec vec]';
imagesc((-dB_bottom:-dB_top),(1:2),barr)
xlabel('dB colormap')
