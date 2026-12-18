function handles = animateMechanism(handles,results,index,options)
%ANIMATEMECHANISM Render one frame by updating persistent graphics.
if nargin < 4, options=struct('trail',true,'overlay',false); end
handles = updateMechanism(handles,results,index,options);
end
