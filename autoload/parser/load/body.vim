"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  06.07.2022
"
"-------------------------------------------------------------------------------

"-------------------------------------------------------------------------------
"    CLASS
"-------------------------------------------------------------------------------

function! parser#load#body#Load() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *LOAD_BODY keyword object.
  " Inherits:
  "   Keyword class.
  " Returns:
  "   List of sensor objects base on keyword object.
  "-----------------------------------------------------------------------------

  "-----------------------------------------------------------------------------

  let s:lines = [self.name]

  let s:layout = [[#{header:'kwname', len:80, type:'C'}]]
  let s:LAYOUT = s:layout->copy()

  let s:cards = []
  if self.name =~? 'PARTS'
    let s:cards += [function('s:Card1b')]
  else
    let s:cards += [function('s:Card1a1')]
    if self.name =~? 'VECTOR'
      let s:cards += [function('s:Card1a2')]
    endif
  endif
  let inst_cards = s:cards->copy()

  "-----------------------------------------------------------------------------
  " main loop over datalines
  let insts = [] " list to collect keyword instances
  let s:inst = self->copy()
  let dlnr = 0 " dataline number
  for i in range(1, self.lines->len()-1)
    if self.lines[i][0] == '$'
      " COMMENT ------------------------------------------------------------------
      call s:CardComment()
    else
      " DATALINE -----------------------------------------------------------------
      call call(s:cards->get(dlnr, function('s:CardUnknown')), [[dlnr, self.lines[i], self.FIRST+i]])
      " BLOCK END ----------------------------------------------------------------
      if dlnr == s:cards->len()-1 " last function in the list
        let s:inst.lines = s:lines
        let s:inst.layout = s:layout
        " new instance added
        call add(insts, s:inst->copy())
        " reset for new instance
        let dlnr = 0
        let s:lines = [self.name]
        let s:layout = [s:layout[0]]
        let s:cards = inst_cards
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
"    METHODS
"-------------------------------------------------------------------------------

function s:CardComment()
  let s:layout += [[
    \ #{header:'comment', len:80, type:'C'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:CardUnknown()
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

function! s:Card1a1(args)
  let pos  = a:args[0]
  let line = a:args[1]
  let lnum = a:args[2]

  let s:lines += [line]
  let s:layout += [[
    \ #{header:   'lcid', len:10, type:'I'},
    \ #{header:     'sf', len:10, type:'F'},
    \ #{header: 'lciddr', len:10, type:'I'},
    \ #{header:     'xc', len:10, type:'F'},
    \ #{header:     'yc', len:10, type:'F'},
    \ #{header:     'zc', len:10, type:'F'},
    \ #{header:    'cid', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

endfunction

function! s:Card1a2(args)
  let pos  = a:args[0]
  let line = a:args[1]
  let lnum = a:args[2]

  let s:lines += [line]
  let s:layout += [[
    \ #{header: 'v1', len:10, type:'F'},
    \ #{header: 'v2', len:10, type:'F'},
    \ #{header: 'v3', len:10, type:'F'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

endfunction

function! s:Card1b(args)
  let pos  = a:args[0]
  let line = a:args[1]
  let lnum = a:args[2]

  let s:lines += [line]
  let s:layout += [[
    \ #{header: 'psid', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

endfunction

"-------------------------------------EOF---------------------------------------
