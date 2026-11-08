function eaten = F_Responder(d, event)
%F_RESPONDER  Only the cast takes keys.
if d.finalestage == 2
    eaten = F_CastResponder(d, event);
    return;
end
eaten = false;
end
