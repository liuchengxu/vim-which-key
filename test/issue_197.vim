set nocompatible
set runtimepath^=.
let g:which_key_flatten = 0
runtime plugin/which_key.vim

let g:expr_calls = 0
let g:executed = 0
function! TestDeferredExpression() abort
  let g:expr_calls += 1
  return ":let g:executed += " . g:expr_value . "\<CR>"
endfunction
function! s:ScriptExpression() abort
  let g:expr_calls += 1
  return ":let g:executed += 5\<CR>"
endfunction
let g:expr_value = 2
nnoremap <expr> ,rg TestDeferredExpression()
nnoremap <expr> ,rs <SID>ScriptExpression()
nnoremap ,ra :let g:executed += 10<CR>
let mappings = {}
call which_key#mappings#parse(',', mappings, 'n')
call assert_equal(0, g:expr_calls, 'parsing must not evaluate the expression')
let g:expr_value = 3
execute mappings[','].r.g[0]
call feedkeys('', 'x')
call assert_equal(1, g:expr_calls, 'selection evaluates the expression once')
call assert_equal(3, g:executed, 'selection uses the current value')
execute mappings[','].r.a[0]
call feedkeys('', 'x')
call assert_equal(13, g:executed, 'ordinary mappings still execute')
execute mappings[','].r.s[0]
call feedkeys('', 'x')
call assert_equal(2, g:expr_calls, 'script-local expression evaluates on selection')
call assert_equal(18, g:executed, 'script-local expression executes')
if has('nvim-0.7')
  call nvim_set_keymap('n', ',rd', 'TestDeferredExpression()', {
        \ 'expr': v:true, 'noremap': v:true, 'desc': 'Described expression',
        \ })
  let mappings = {}
  call which_key#mappings#parse(',', mappings, 'n')
  call assert_equal(2, g:expr_calls, 'described mapping does not evaluate during parsing')
  execute mappings[','].r.d[0]
  call feedkeys('', 'x')
  call assert_equal(3, g:expr_calls, 'described mapping evaluates on selection')
  call assert_equal(21, g:executed, 'the description is never executed')
endif
if len(v:errors)
  for error in v:errors
    echomsg error
  endfor
  cquit 1
endif
qa!
