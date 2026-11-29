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

let s:Split = function('lsdyna_common#Split')

"-------------------------------------------------------------------------------
"    CLASS
"-------------------------------------------------------------------------------

function! parser#parameter#parameter#Parameter() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *PARAMETER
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
  let s:cards = []
  let s:cards += [function('s:Card1')]

  "-----------------------------------------------------------------------------
  " main loop over datalines
  let insts = [] " list to collect keyword instances
  let dlnr = 0 " dataline number
  for i in range(1, self.lines->len()-1)
    if self.lines[i][0] == '$'
      call s:CardComment()
    else
      call call(s:cards->get(dlnr, s:cards[-1]), [[self.lines[i], self.FIRST+i, dlnr]])
      " BLOCK END ----------------------------------------------------------------
      if dlnr == s:cards->len()-1 " last function in the list
        for param in s:params
          let param.lines  = s:lines
          let param.layout = s:layout 
          call add(insts, self->copy()->extend(param))
        endfor
        " reset for new instance
        let dlnr = 0
        let s:lines = [self.name]
        let s:layout = [s:layout[0]]
        let s:params = []
      else
        " next dataline
        let dlnr += 1
      endif
    endif
  endfor

  "-----------------------------------------------------------------------------
  let self.layout = s:LAYOUT
  let self.len    = insts->len()
 
  return insts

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
  let dlnum = a:args[2]

  let s:lines += [line] 
" let s:layout += [[
"   \ #{header: 'prmr1', len:10, type:'C'},
"   \ #{header:  'val1', len:10, type:'C'},
"   \ #{header: 'prmr2', len:10, type:'C'},
"   \ #{header:  'val2', len:10, type:'C'},
"   \ #{header: 'prmr3', len:10, type:'C'},
"   \ #{header:  'val3', len:10, type:'C'},
"   \ #{header: 'prmr4', len:10, type:'C'},
"   \ #{header:  'val4', len:10, type:'C'},
"   \ ]]
  let s:layout += [[
    \ #{header:     'T', len: 1, type:'C'},
    \ #{header: 'prmr1', len: 9, type:'C'},
    \ #{header:  'val1', len:10, type:'F'},
    \ #{header:     'T', len: 1, type:'C'},
    \ #{header: 'prmr2', len: 9, type:'C'},
    \ #{header:  'val2', len:10, type:'F'},
    \ #{header:     'T', len: 1, type:'C'},
    \ #{header: 'prmr3', len: 9, type:'C'},
    \ #{header:  'val3', len:10, type:'F'},
    \ #{header:     'T', len: 1, type:'C'},
    \ #{header: 'prmr4', len: 9, type:'C'},
    \ #{header:  'val4', len:10, type:'F'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  let layout = s:LAYOUT[-1]->copy()->map({_,i->i.len})
  let col = line->s:Split(layout)->filter('v:val !~? "^\\s*$"')

  " *PARAMETER card1 can have up to 4 parameter, three columns each
  let s:params = []
  for i in range(0, col->len()-1, 3)
    let param = {}
    let param.lnum  = lnum
    let param.lines = [s:kwname]
    let param.lines += [line]
    let param.ptype = col->get(i,'')->toupper()
    let param.pname = col->get(i+1,'')->trim()
    let param.id    = param.pname
    let param.pval  = col->get(i+2,'')->substitute('[&<> ]','','g')
    let param.peval = lsdyna_parameter#Eval(param.pval)
    let param.Qf    = function('<SID>Qf')
    let param.Omni  = function('<SID>Omni')
    call add(s:params, param->copy())
    " add parameter to global list used in Eval function
    if !has_key(g:lsdyna_manager_parameters, toupper(param.pname))
      let g:lsdyna_manager_parameters[toupper(param.pname)] = param.peval
    endif
  endfor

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
    call remove(qftext, 'layout')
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
