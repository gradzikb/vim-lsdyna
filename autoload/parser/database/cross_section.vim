"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  23.07.2022
"
"-------------------------------------------------------------------------------

let s:Split = function('lsdyna_common#Split')

"-------------------------------------------------------------------------------
"    CLASS
"-------------------------------------------------------------------------------

function! parser#database#cross_section#Database() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *DATABASE_CROSS_SECTION
  "-----------------------------------------------------------------------------

  " get rid stuff I do not want to inherit
  call filter(self, 'v:key[0] != "_"')

  "-----------------------------------------------------------------------------

  let s:local = {} " local dict used to exchange data between functions
  let s:lines = [self.name]
  let s:layout = [] " instance layout
  let s:LAYOUT = [] " keyword layout

  let s:layout += [[
      \ #{header:'kwname', len:80, type:'C'}
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  "-----------------------------------------------------------------------------
  " set layout base on keyword options
  let s:cards = []
  if self.name =~? '_ID'
    call add(s:cards, function('s:CardId'))
  endif
  if self.name =~? '_PLANE'
    call add(s:cards, function('s:Card1plane'))
    call add(s:cards, function('s:Card2plane'))
  elseif self.name =~? '_SET'
    call add(s:cards, function('s:Card1set'))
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
      call call(s:cards->get(dlnr, function('s:CardUnknown')), [[dlnr, self.lines[i], self.FIRST+i]])
      " BLOCK END ----------------------------------------------------------------
      if dlnr == s:cards->len()-1 " last function in the list
        let s:inst.lines = s:lines
        let s:inst.layout = s:layout
        let s:inst.SetTitle = function('s:SetTitle')
        let s:inst.SetId = function('s:SetId')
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
"    CARDS
"-------------------------------------------------------------------------------

function s:CardComment(line)
  let s:lines += [a:line]
  let s:layout += [[
    \ #{header:'comment', len:80, type:'C'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:CardUnknown(args)
  let s:lines += [a:args[1]]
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

function s:CardId(args)
  let pos = a:args[0]
  let line = a:args[1]
  let lnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:   'csid', len:10, type:'I'},
    \ #{header:'heading', len:70, type:'C'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  let layout = s:layout[-1]->copy()->map({_,i->i.len})
  let col = line->s:Split(layout)
  let s:local.id = col[0]
  let s:local.title = col[1]
endfunction

function s:Card1plane(args)
  let pos = a:args[0]
  let line = a:args[1]
  let lnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:   'psid', len:10, type:'I'},
    \ #{header:    'xct', len:10, type:'F'},
    \ #{header:    'yct', len:10, type:'F'},
    \ #{header:    'zct', len:10, type:'F'},
    \ #{header:    'xch', len:10, type:'F'},
    \ #{header:    'ych', len:10, type:'F'},
    \ #{header:    'zch', len:10, type:'F'},
    \ #{header: 'radius', len:10, type:'F'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  let layout = s:layout[-1]->copy()->map({_,i->i.len})
  let col = line->s:Split(layout)
  let s:inst.id = get(s:local, 'id', col[0])->str2nr()
  let s:inst.title = get(s:local, 'title', '')->trim()
  let s:inst.lnum = lnum
endfunction

function s:Card2plane(args)
  let pos = a:args[0]
  let line = a:args[1]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'xhev', len:10, type:'F'},
    \ #{header: 'yhev', len:10, type:'F'},
    \ #{header: 'zhev', len:10, type:'F'},
    \ #{header: 'lenl', len:10, type:'F'},
    \ #{header: 'lenm', len:10, type:'F'},
    \ #{header:   'id', len:10, type:'F'},
    \ #{header:'itype', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card1set(args)
  let pos = a:args[0]
  let line = a:args[1]
  let lnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:  'nsid', len:10, type:'I'},
    \ #{header:  'hsid', len:10, type:'I'},
    \ #{header:  'bsid', len:10, type:'I'},
    \ #{header:  'ssid', len:10, type:'I'},
    \ #{header:  'tsid', len:10, type:'I'},
    \ #{header:  'dsid', len:10, type:'I'},
    \ #{header:    'id', len:10, type:'I'},
    \ #{header: 'itype', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  let layout = s:layout[-1]->copy()->map({_,i->i.len})
  let col = line->s:Split(layout)
  let s:inst.id = get(s:local, 'id', col[0])->str2nr()
  let s:inst.title = get(s:local, 'title', '')->trim()
  let s:inst.lnum = lnum
endfunction

"-------------------------------------------------------------------------------
"    Functions
"-------------------------------------------------------------------------------

function! s:SetTitle(title) dict

  "-----------------------------------------------------------------------------
  " Method:
  "   Set a new title for *DATABASE_CROSS_SECTION keyword.
  "-----------------------------------------------------------------------------

  if self.type =~? '_ID'  
    for i in range(1, len(self.lines)-1)
      if self.lines[i][0] != '$'
        let self.lines[i] = self.lines[i][:9] . a:title
        let self.title = a:title
        break
      endif
    endfor
  endif

endfunction

function! s:SetId(id) dict

  "-----------------------------------------------------------------------------
  " Method:
  "   Set a new title for *DATABASE_CROSS_SECTION keyword.
  "-----------------------------------------------------------------------------

  if self.type =~? '_ID'  
    for i in range(1, len(self.lines)-1)
      if self.lines[i][0] != '$'
        let self.lines[i] = printf("%10s", a:id) .. self.lines[i][10:]
        let self.id = a:id
        break
      endif
    endfor
  endif

endfunction

"-------------------------------------EOF---------------------------------------
