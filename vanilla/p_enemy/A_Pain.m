function A_Pain(d, actor)
%A_PAIN  The pain sound of a mobj.
if d.mi_painsound(d.mo_type(actor) + 1)
    S_StartSound(d, actor, d.mi_painsound(d.mo_type(actor) + 1));
end
end
