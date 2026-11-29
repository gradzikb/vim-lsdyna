"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  08.08.2022
"
"-------------------------------------------------------------------------------

"-------------------------------------------------------------------------------
"    CLASS
"-------------------------------------------------------------------------------

function! parser#include#path#Include() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *INCLUDE_PATH
  "-----------------------------------------------------------------------------

  " get rid stuff I do not want to inherit
  call filter(self, 'v:key[0] != "_"')

  "-----------------------------------------------------------------------------

  let s:local = {} " local dict used to exchange data between functions
  let s:lines = [self.name]

  let s:layout = [[
      \ #{header:'kwname', len:80, type:'C'}
    \ ]]
  let s:LAYOUT = [s:layout[-1]]

  "-----------------------------------------------------------------------------
  " cards
  let s:cards = []
  let s:cards += [function('s:Card1')]
  let inst_cards = s:cards->copy()

  "-----------------------------------------------------------------------------
  " main loop over datalines
  let insts = []
  let s:inst = self->copy()
  let dlnr = 0 " dataline number
  for i in range(1, self.lines->len()-1)

    if self.lines[i][0] == '$'
      call s:CardComment(self.lines[i])
    else
      call call(s:cards->get(dlnr, function('s:Card1')), [[self.lines[i], self.FIRST+i, dlnr]])
      " BLOCK END ----------------------------------------------------------------
      if dlnr == s:cards->len()-1 " last function in the list
        " set include instance
        let s:inst.lines = s:lines
        let s:inst.layout = s:layout 
        let s:inst.path = s:path->fnamemodify(':gs|\|/|')->fnamemodify(':s|/\?$|/|')
        let s:inst.pathraw = s:path
        let s:inst.read = <SID>IsDirectory(s:path)
        let s:inst.Qf = function('s:Qf')
        let s:inst.SetPath = function('parser#include#include#SetPath')
        " new instance added
        call add(insts, s:inst->copy())
        " reset for new instance
        let dlnr = 0
        let s:lines = [self.name]
        let s:layout = [s:layout[0]]
        let s:cards = copy(inst_cards)
        unlet s:path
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
"    Card functions
"-------------------------------------------------------------------------------

function s:CardComment(args)
  let s:lines += [a:args] 
  let s:layout += [[
    \ #{header:'comment', len:80, type:'C'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:CardUnknown(args)
  let s:layout += [[
    \ #{header:'col1', len:10, type:'C'},
    \ #{header:'col2', len:10, type:'C'},
    \ #{header:'col3', len:10, type:'C'},
    \ #{header:'col4', len:10, type:'C'},
    \ #{header:'col5', len:10, type:'C'},
    \ #{header:'col6', len:10, type:'C'},
    \ #{header:'col7', len:10, type:'C'},
    \ #{header:'col8', len:10, type:'C'},
    \ ]]
endfunction

"-------------------------------------------------------------------------------
"    *INCLUDE
"-------------------------------------------------------------------------------

function s:Card1(args)
  let line  = a:args[0]->trim()
  let lnum  = a:args[1]
  let dlnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'filename', len:80, type:'C'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  " collect path info
  if !exists('s:path')
    let s:inst.pathlnum1 = lnum
    let s:path = line->substitute(' +\s*$','','')
  else
    let s:path ..= line->substitute(' +\s*$','','')
  endif
  let s:inst.pathlnum2 = lnum

  " in case of multi line definition extend my cards list by another card
  if line =~? ' +\s*$' 
    call insert(s:cards, function('s:Card1'), dlnum+1)
  endif

endfunction

"-------------------------------------------------------------------------------
"    LOCAL FUNCTIONS
"-------------------------------------------------------------------------------

function! s:Qf() dict

  "-----------------------------------------------------------------------------
  " Method:
  "   Convert kword object to quickfix item.
  "-----------------------------------------------------------------------------

    let qf = {}
    let qf.bufnr = self.bufnr
    let qf.lnum  = self.pathlnum2
    let qf.col   = 1
    let qf.type  = 'I'
    let qftext = copy(self)
    call filter(qftext, 'type(v:val) != v:t_func') 
    call remove(qftext, 'lines')
    call remove(qftext, 'layout')
    let qf.text  = string(qftext)

  return qf

endfunction

function! s:IsDirectory(path)

  if has('win32') || has('win64')
    " when I am on Windows I ignore linux absolute path
    if a:path[0] == '/'
      return -1
    endif
  else
    " when I am on Linux I ignore Windows absolute path
    if a:path[0] == '\' || a:path[0:1] =~? '\a:'
      return -1
    endif
  endif

  return isdirectory(a:path)

endfunction

"-------------------------------------EOF---------------------------------------
