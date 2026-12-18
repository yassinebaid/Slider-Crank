function handles = resetAnimation(handles,results,options)
%RESETANIMATION Return the mechanism view to the first simulation frame.
if nargin < 3, options=struct('trail',true,'overlay',false); end
handles = updateMechanism(handles,results,1,options);
end
