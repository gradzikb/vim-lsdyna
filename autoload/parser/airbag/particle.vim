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

function! parser#airbag#particle#Airbag() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *AIRBAG_PARTICLE object.
  "-----------------------------------------------------------------------------

  " get rid stuff I do not want to inherit
  call filter(self, 'v:key[0] != "_"')

  "-----------------------------------------------------------------------------

  let s:layout = []
  let s:layout += [[
      \ #{header:'kwname', len:80, type:'C'}
    \ ]]

  let s:lines = [self.name]

  "-----------------------------------------------------------------------------
  " base cards layout
  let s:cards = [
              \ function('s:Card1'),
              \ function('s:Card2'),
              \ function('s:Card4'),
              \ ]

  "-----------------------------------------------------------------------------
  " extend layout base on keyword options
  if self.name =~? '_MPP'
    call insert(s:cards, function('s:CardMPP'), 0)
  endif
  if self.name =~? '[_TITLE\|_ID]'
    call insert(s:cards, function('s:CardTitle'), 0)
  endif
  if self.name =~? '_MOLEFRACTION'
    let s:molefraction = v:true
  else
    let s:molefraction = v:true
  endif

  "-----------------------------------------------------------------------------
  " main loop over datalines
  let s:airbag = self->copy()
  let dlnr = 0 " dataline number
  for i in range(1, self.lines->len()-1)

    " $ ------------------------------------------------------------------------
    if self.lines[i][0] == '$'
      call s:CardComment()
      continue
    endif

    " CARD ---------------------------------------------------------------------
    call call(s:cards->get(dlnr, function('s:Card')), [[dlnr, self.lines[i]]])
    " next dataline
    let dlnr += 1
  
  endfor

  "-----------------------------------------------------------------------------
  let s:airbag.layout = s:layout
  let self.layout = s:layout
  let self.len    = 1 " there is always one airbag
 
  return [s:airbag]

endfunction

"-------------------------------------------------------------------------------

function s:Card(args)
  let pos = a:args[0]
  let line = a:args[1]
  let s:lines += [line] 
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

function s:CardComment()
  let s:layout += [[
    \ #{header:'comment', len:80, type:'C'},
    \ ]]
endfunction

function s:CardMPP(args)
  let pos = a:args[0]
  let line = a:args[1]
  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'sx', len:10, type:'F'},
    \ #{header: 'sy', len:10, type:'F'},
    \ #{header: 'sz', len:10, type:'F'},
    \ ]]
endfunction

function s:CardTitle(args)
  let pos = a:args[0]
  let line = a:args[1]
  let s:lines += [line] 
  let s:layout += [[
    \ #{header:  'bagid', len:10, type:'I'},
    \ #{header:'heading', len:60, type:'C'},
    \ ]]
  let layout = s:layout[-1]->copy()->map({_,i->i.len})
  let row = line->s:Split(layout)
  let s:id = row[0]->str2nr()
  let s:title = row[1]
endfunction

function s:Card1(args)
  let pos = a:args[0]
  let line = a:args[1]
  let s:lines += [line] 
  let s:layout += [[
    \ #{header:   'sid1', len:10, type:'I'},
    \ #{header: 'stype1', len:10, type:'I'},
    \ #{header:   'sid2', len:10, type:'I'},
    \ #{header: 'stype2', len:10, type:'I'},
    \ #{header:  'block', len:10, type:'I'},
    \ #{header: 'npdata', len:10, type:'I'},
    \ #{header:   'fric', len:10, type:'F'},
    \ #{header:   'irpd', len:10, type:'I'},
    \ ]]
  let layout = s:layout[-1]->copy()->map({_,i->i.len})
  let row = line->s:Split(layout)
  let s:airbag.id = exists('s:id') ? s:id : 0
  let s:airbag.title = exists('s:title') ? s:title : ''
  let s:sid2 = row[2]->str2nr()
  let s:stype2 = row[3]->str2nr()
  let s:npdata = row[5]->str2nr()
endfunction

function s:Card2(args)
  let pos = a:args[0]
  let line = a:args[1]
  let s:lines += [line] 
  let s:layout += [[
    \ #{header:     'np', len:10, type:'F'},
    \ #{header:   'unit', len:10, type:'I'},
    \ #{header: 'visflg', len:10, type:'I'},
    \ #{header:   'tatm', len:10, type:'F'},
    \ #{header:   'patm', len:10, type:'F'},
    \ #{header:  'nvent', len:10, type:'I'},
    \ #{header:   'tend', len:10, type:'F'},
    \ #{header:    'tsw', len:10, type:'F'},
    \ ]]
  let layout = s:layout[-1]->copy()->map({_,i->i.len})
  let row = line->s:Split(layout)
  let s:nvent = row[5]->str2nr()
  let unit = row[1]->str2nr()
  " optional unit card
  if unit == 3
    call insert(s:cards, function('s:Card3'), pos)
  endif
endfunction

function s:Card3(args)
  let pos = a:args[0]
  let line = a:args[1]
  let s:lines += [line] 
  let s:layout += [[
    \ #{header:  'empty', len:10, type:'C'},
    \ #{header:   'mass', len:10, type:'F'},
    \ #{header:  'empty', len:10, type:'C'},
    \ #{header:   'time', len:10, type:'I'},
    \ #{header:  'empty', len:10, type:'C'},
    \ #{header: 'length', len:10, type:'F'},
    \ ]]
endfunction

function s:Card4(args)
  let pos = a:args[0]
  let line = a:args[1]
  let s:lines += [line] 
  let s:layout += [[
    \ #{header:  'iair', len:10, type:'I'},
    \ #{header:  'ngas', len:10, type:'I'},
    \ #{header: 'norif', len:10, type:'I'},
    \ #{header:  'nid1', len:10, type:'I'},
    \ #{header:  'nid2', len:10, type:'I'},
    \ #{header:  'nid3', len:10, type:'I'},
    \ #{header:   'chm', len:10, type:'I'},
    \ #{header:'cd_ext', len:10, type:'F'},
    \ ]]
  let layout = s:layout[-1]->copy()->map({_,i->i.len})
  let row = line->s:Split(layout)
  " all new cards are added in reverse order and push up
  " orifice card
  let norif = row[2]->str2nr()
  for i in range(norif)
    call insert(s:cards, function('s:Card11'), pos+1)
  endfor
  " gas card
  let ngas = row[1]->str2nr()
  for i in range(ngas)
    call insert(s:cards, function('s:Card10'), pos+1)
  endfor
  " molefraction card
  if s:molefraction
    call insert(s:cards, function('s:Card9'), pos+1)
  endif 
  "air card
  let iair = row[0]->str2nr()
  if iair > 0
    call insert(s:cards, function('s:Card8'), pos+1)
  endif
  " vent hole cards
  for i in range(s:nvent)
    call insert(s:cards, function('s:Card7'), pos+1)
  endfor
  " heat convenction part set cards
  for i in range(s:npdata)
    call insert(s:cards, function('s:Card6'), pos+1)
  endfor
  " internal parts set cards
  if s:stype2 == 2
    for i in range(s:sid2)
      call insert(s:cards, function('s:Card5'), pos+1)
    endfor
  endif

endfunction

function s:Card5(args)
  let pos = a:args[0]
  let line = a:args[1]
  let s:lines += [line] 
  let s:layout += [[
    \ #{header:  'sidup', len:10, type:'I'},
    \ #{header:  'styup', len:10, type:'I'},
    \ #{header:  'pfrac', len:10, type:'F'},
    \ #{header:'linking', len:10, type:'I'},
    \ ]]
endfunction

function s:Card6(args)
  let pos = a:args[0]
  let line = a:args[1]
  let s:lines += [line] 
  let s:layout += [[
    \ #{header:  'sidh', len:10, type:'I'},
    \ #{header:'stypeh', len:10, type:'I'},
    \ #{header: 'hconv', len:10, type:'F'},
    \ #{header: 'pfric', len:10, type:'F'},
    \ #{header:'sdfblk', len:10, type:'F'},
    \ #{header:    'kp', len:10, type:'F'},
    \ #{header:  'inip', len:10, type:'I'},
    \ ]]
endfunction

function s:Card7(args)
  let pos = a:args[0]
  let line = a:args[1]
  let s:lines += [line] 
  let s:layout += [[
    \ #{header:  'sid3', len:10, type:'I'},
    \ #{header:'stype3', len:10, type:'I'},
    \ #{header:   'c23', len:10, type:'F'},
    \ #{header:'lctc23', len:10, type:'I'},
    \ #{header:'lcpc23', len:10, type:'I'},
    \ #{header: 'enh_v', len:10, type:'I'},
    \ #{header:  'ppop', len:10, type:'F'},
    \ ]]
endfunction

function s:Card8(args)
  let pos = a:args[0]
  let line = a:args[1]
  let s:lines += [line] 
  let s:layout += [[
    \ #{header:  'pair', len:10, type:'F'},
    \ #{header:  'tair', len:10, type:'F'},
    \ #{header: 'xmair', len:10, type:'F'},
    \ #{header:  'aair', len:10, type:'F'},
    \ #{header:  'bair', len:10, type:'F'},
    \ #{header:  'cair', len:10, type:'F'},
    \ #{header: 'napir', len:10, type:'I'},
    \ #{header: 'nprlx', len:10, type:'F'},
    \ ]]
endfunction

function s:Card9(args)
  let pos = a:args[0]
  let line = a:args[1]
  let s:lines += [line] 
  let s:layout += [[
    \ #{header:  'lcmass', len:10, type:'I'},
    \ ]]
endfunction

function s:Card10(args)
  let pos = a:args[0]
  let line = a:args[1]
  let s:lines += [line] 
  let s:layout += [[
    \ #{header:  'lcmi', len:10, type:'I'},
    \ #{header:  'lcti', len:10, type:'I'},
    \ #{header:   'xmi', len:10, type:'F'},
    \ #{header:    'ai', len:10, type:'F'},
    \ #{header:    'bi', len:10, type:'F'},
    \ #{header:    'ci', len:10, type:'F'},
    \ #{header: 'infgi', len:10, type:'I'},
    \ ]]
endfunction

function s:Card11(args)
  let pos = a:args[0]
  let line = a:args[1]
  let s:lines += [line] 
  let s:layout += [[
    \ #{header:  'nidi', len:10, type:'I'},
    \ #{header:   'ani', len:10, type:'F'},
    \ #{header:   'vdi', len:10, type:'I'},
    \ #{header:   'cai', len:10, type:'F'},
    \ #{header: 'infoi', len:10, type:'I'},
    \ #{header:  'imom', len:10, type:'I'},
    \ #{header:  'iang', len:10, type:'I'},
    \ #{header:'chm_id', len:10, type:'I'},
    \ ]]
endfunction

"-------------------------------------EOF---------------------------------------
