function handles = initializeAnimation(ax,params,results,options)
%INITIALIZEANIMATION Prepare persistent mechanism graphics for playback.
if nargin < 4, options=struct('trail',true,'overlay',false); end
handles = drawMechanism(ax,params,results,1,options);
end
