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

function! parser#include#include#Include() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *INCLUDE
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
  if self.name =~? '_NASTRAN'
    let s:cards += [function('s:Card2a')]
  elseif self.name =~? '_TRANSFORM'
    let s:cards += [function('s:Card2b1')]
    let s:cards += [function('s:Card2b2')]
    let s:cards += [function('s:Card2b3')]
    let s:cards += [function('s:Card2b4')]
  endif
  let inst_cards = s:cards->copy()

  "-----------------------------------------------------------------------------
  " main loop over datalines
  let insts = [] " list to collect keyword instances
  let s:inst = self->copy()
  let dlnr = 0 " dataline number
  for i in range(1, self.lines->len()-1)

    if self.lines[i][0] == '$'
      call s:CardComment(self.lines[i])
    else
      call call(s:cards->get(dlnr, function('s:CardUnknown')), [[self.lines[i], self.FIRST+i, dlnr]])
      " BLOCK END ----------------------------------------------------------------
      if dlnr == s:cards->len()-1 " last function in the list
        " set include instance
        let s:inst.lines = s:lines
        let s:inst.layout = s:layout 
        let s:inst.pathraw = s:path
        let file = lsdyna_include#Resolve(s:path)
        "let s:inst.path = file.path->fnamemodify(':gs|\|/|')
        let s:inst.path = file.read ? file.path : simplify(getcwd()..'/'..file.path)
        "let s:inst.pathfull = file.read ? file.path getcwd()..'/'..file.path
        let s:inst.read = file.read
        let s:inst.Qf = function('s:Qf')
        let s:inst.SetPath = function('parser#include#include#SetPath')
        " new instance added
        call add(insts, s:inst->copy())
        " reset for new instance
        let dlnr = 0
        let s:lines = [self.name]
        let s:layout = [s:layout[0]]
        let s:cards = inst_cards
        unlet s:path " Destroy variable so I know next line is first for new include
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

  " in case of multiline definition next keyword is card1
  if line =~? ' +\s*$' 
    call insert(s:cards, function('s:Card1'), dlnum+1)
  endif

endfunction

function s:Card2a(args)
  let line  = a:args[0]
  let lnum  = a:args[1]
  let dlnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:  'beamdf', len:10, type:'I'},
    \ #{header: 'shelldf', len:10, type:'I'},
    \ #{header: 'soliddf', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card2b1(args)
  let line  = a:args[0]
  let lnum  = a:args[1]
  let dlnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'idnoff', len:10, type:'I'},
    \ #{header: 'ideoff', len:10, type:'I'},
    \ #{header: 'idpoff', len:10, type:'I'},
    \ #{header: 'idmoff', len:10, type:'I'},
    \ #{header: 'idsoff', len:10, type:'I'},
    \ #{header: 'idfoff', len:10, type:'I'},
    \ #{header: 'iddoff', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card2b2(args)
  let line  = a:args[0]
  let lnum  = a:args[1]
  let dlnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'idroff', len:10, type:'I'},
    \ #{header:  'empty', len:10, type:'C'},
    \ #{header: 'prefix', len:10, type:'C'},
    \ #{header: 'suffix', len:10, type:'C'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card2b3(args)
  let line  = a:args[0]
  let lnum  = a:args[1]
  let dlnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:  'fctmas', len:10, type:'F'},
    \ #{header:  'fcttim', len:10, type:'F'},
    \ #{header:  'fcttem', len:10, type:'F'},
    \ #{header:  'fcttem', len:10, type:'F'},
    \ #{header: 'incout1', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card2b4(args)
  let line  = a:args[0]
  let lnum  = a:args[1]
  let dlnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'tranid', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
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

function! parser#include#include#SetPath(path, flag) dict

  "-----------------------------------------------------------------------------
  " Method:
  "   Set *INCLUDE path to new or old value in specific format (single line,
  "   multi line)
  " Arguments:
  "   - path : string with new path, if empty '' path is not change
  "   - flag : flag to define path format
  "            s : whole path is set in single line
  "            m : whole path is set with multi line
  " Returns:
  "   -
  "-----------------------------------------------------------------------------

  let path = empty(a:path) ? self.pathraw : a:path
  if empty(a:flag)
    let flag = len(path)>80 ? 'm' : 's'
  else
    let flag = a:flag
  endif  

  if flag =~? 's'

    let lnum1 = self.pathlnum1 - self.FIRST
    let lnum2 = self.pathlnum2 - self.FIRST
    let lines = self.lines[0:lnum1-1] + [path] + self.lines[lnum2+1:]

  elseif flag =~? 'm'

    " include path
    let pathname = fnamemodify(path, ':h') .. '/'
    let filename = fnamemodify(path, ':t')

    " split path over two first lines and file name put into 3rd line
    " this can be done only if path length can fit into two lines (max 156
    " signs) and file name can be fit into one line (max 80 signs)
    let multi_line_path = ''
    if len(pathname) <= 156 && len(filename) <= 80

      " I am try to not to cut directory name in the middle
      " look for last separator position in first 78 signs (max what I can put
      " inot one line), next check does the rest of pathname can be fit into
      " second line (another 78 signs) if not make cut at max position
      let lnum1_end = strridx(pathname, '/', 78)
      if lnum1_end > -1 && len(pathname)-lnum1_end < 78
        let cut_pos = lnum1_end+1
      else
        let cut_pos = 78
      endif

      for i in range(1, len(pathname))
        let multi_line_path = multi_line_path .. pathname[i-1]
        if i == cut_pos || i == 156 || (i == len(pathname) && !empty(filename))
          let multi_line_path = multi_line_path .. ' +'
        endif
      endfor

      let multi_line_path = multi_line_path .. filename

    " split everything equaly over all three lines
    else

      for i in range(1, len(path))
        let multi_line_path = multi_line_path .. path[i-1]
        if i == 78 || i == 156
          let multi_line_path = multi_line_path .. ' +'
        endif
      endfor

    endif

    let lnum1 = self.pathlnum1 - self.FIRST
    let lnum2 = self.pathlnum2 - self.FIRST
    let lines = self.lines[0:lnum1-1] + split(multi_line_path, ' +\zs') + self.lines[lnum2+1:]

  endif

  let self.pathlnum2 = self.pathlnum2 + (len(lines) - len(self.lines)) " update position of last line in path
  let self.lines = lines

endfunction

"-------------------------------------EOF---------------------------------------
