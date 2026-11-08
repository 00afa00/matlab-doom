function I_QueueEvent(d, type, data1, data2, data3)
%I_QUEUEEVENT  Puts an event in the queue that I_StartTic empties.
d.i_evq(end + 1, :) = [type data1 data2 data3];
end
