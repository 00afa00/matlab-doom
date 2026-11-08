function dl = P_MakeDivline(d, ln)
%P_MAKEDIVLINE  The divline of a line, as a struct.
v1 = d.ln_v1(ln);
dl.x = d.vx(v1);
dl.y = d.vy(v1);
dl.dx = d.ln_dx(ln);
dl.dy = d.ln_dy(ln);
end
