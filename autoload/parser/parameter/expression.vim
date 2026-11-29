"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  07.08.2022
"
"-------------------------------------------------------------------------------

"-------------------------------------------------------------------------------
"    CLASS
"-------------------------------------------------------------------------------

function! parser#parameter#expression#Parameter() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *PARAMETER_EXPRESSION
  "-----------------------------------------------------------------------------

  " get rid stuff I do not want to inherit
  call filter(self, 'v:key[0] != "_"')

  " global list of all parameters and there values, need for evaluation of
  " parameters values when depend on other parameters
  if !exists('g:lsdyna_manager_parameters')
    let g:lsdyna_manager_parameters = {}
  endif

  "-----------------------------------------------------------------------------

  let s:lines = [self.name]
  let s:kwname = self.name

  let s:layout = [[
      \ #{header:'kwname', len:80, type:'C'}
    \ ]]
  let s:LAYOUT = [s:layout[-1]]

  "-----------------------------------------------------------------------------
  " set cards
  "let s:cards = []
  "let s:cards += [function('s:Card1')]

  "-----------------------------------------------------------------------------
  " main loop over datalines
  let s:insts = [] " list to collect keyword instances
  for i in range(1, self.lines->len()-1)
    if self.lines[i][0] == '$'
      call s:CardComment()
    elseif self.lines[i][0] =~? '[IRC]'
      call s:Card1([self.lines[i], self.FIRST+i])
      call add(s:insts, self->copy()->extend(s:inst->copy()))
    else
      call s:Card1cont([self.lines[i], self.FIRST+i])
    endif
  endfor

  for param in s:insts
      let param.peval = lsdyna_parameter#Eval(param.pval)
      if !has_key(g:lsdyna_manager_parameters, toupper(param.pname))
        let g:lsdyna_manager_parameters[toupper(param.pname)] = param.peval
      endif
  endfor

  "-----------------------------------------------------------------------------
  let self.layout = s:LAYOUT
  let self.len    = s:insts->len()
 
  return s:insts

endfunction

"-------------------------------------------------------------------------------
"    CARDS
"-------------------------------------------------------------------------------

function s:CardComment()
  let s:layout += [[
    \ #{header:'comment', len:80, type:'C'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card1(args)
  let line  = a:args[0]
  let lnum  = a:args[1]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:    'T', len:1,  type:'C'},
    \ #{header: 'prmr', len:9,  type:'C'},
    \ #{header: 'expr', len:70, type:'C'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  let s:inst = {}
  let s:inst.lnum  = lnum
  let s:inst.lines = [s:kwname, line]
  let s:inst.ptype = line[0]
  let s:inst.pname = line[1:9]->trim() 
  let s:inst.id    = s:inst.pname
  let s:inst.pval  = line[10:]->substitute('[&<> ]','','g')
  let s:inst.Qf    = function('s:Qf')
  let s:inst.Omni  = function('s:Omni')

endfunction

function s:Card1cont(args)
  let line  = a:args[0]
  let lnum  = a:args[1]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'empty', len:10, type:'C'},
    \ #{header:  'expr', len:70, type:'C'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  let s:insts[-1].lines += [line]
  let s:insts[-1].pval ..= line[10:]->substitute('[&<> ]','','g')

endfunction

"-------------------------------------------------------------------------------
"    METHODS
"-------------------------------------------------------------------------------

function! s:Qf() dict

  "-----------------------------------------------------------------------------
  " Method:
  "   Convert kword object to quickfix item.
  "-----------------------------------------------------------------------------

    let qf = {}
    let qf.bufnr = self.bufnr
    let qf.lnum  = self.lnum
    let qf.type  = 'P'
    let qftext = copy(self)
    call filter(qftext, 'type(v:val) != v:t_func') 
    call remove(qftext, 'lines')
    "call remove(qftext, 'layout')
    let qf.text  = string(qftext)

  return qf

endfunction

function! s:Omni() dict

  "-----------------------------------------------------------------------------
  " Method:
  "   Generate omni complete item base on kword.
  "-----------------------------------------------------------------------------

  if self.ptype ==? 'I'
    let peval = printf("%d", self.peval)
  elseif self.ptype ==? 'R'
    let peval = printf("%.4g", str2float(self.peval))
  else
    let peval = self.peval
  endif

  let item = {}
  let item.word = self.pname
  let item.menu = peval
  let item.kind = self.ptype
  let item.dup  = 1
  return item

endfunction

"-------------------------------------EOF---------------------------------------
