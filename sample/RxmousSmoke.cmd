/* Rxmous 1.01 smoke test */
say 'Rxmous 1.01 smoke test'
rr = rxfuncadd('MousInit', 'Rxmous', 'MousInit')
say 'rxfuncadd MousInit rc=' || rr
ini = MousInit()
say 'MousInit rc=' || ini
p = ClickPos()
say 'ClickPos()=[' || p || ']'
p = ClickPos('D')
say "ClickPos('D')=[" || p || ']'
cls = MousClos()
say 'MousClos rc=' || cls
rr = rxfuncdrop('MousInit')
rr = rxfuncdrop('ClickPos')
rr = rxfuncdrop('MousClos')
say 'done'
exit 0
