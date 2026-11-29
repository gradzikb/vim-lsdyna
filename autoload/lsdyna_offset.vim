"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  31.07.2022
"
"-------------------------------------------------------------------------------

def lsdyna_offset#Offset(range: number, lnum1: number, lnum2: number, ...args: list<string>)

  var Split = function('lsdyna_common#Split')

  var ioffs = 0 # id offset
  var eoffs = 0 # element id offset
  var poffs = 0 # part id offset
  var noffs = 0 # node id offset

  # collect arguments
  if len(args) < 2
    echohl WarningMsg | echo 'Err! No offset flag set.' | echohl None
  else
    for i in args->len()->range()
      if args[i] =~? 'i'
        ioffs = args[i + 1]->str2nr()
      endif
      if args[i] =~? 'n'
        noffs = args[i + 1]->str2nr()
      endif
      if args[i] =~? 'e'
        eoffs = args[i + 1]->str2nr()
      endif
      if args[i] =~? 'p'
        poffs = args[i + 1]->str2nr()
      endif
    endfor
  endif

  cclose

  var kw = lsdyna_parser#Keyword({})
  kw._Autodetect()
  kw.Layout(kw)

  # if command used w/o range use all keyword lines
  var  line1 = lnum1 - kw.FIRST
  var  line2 = lnum2 - kw.FIRST
  if range == 0
    line1 = 0
    line2 = kw.LAST - kw.FIRST
  endif

  # loop over lines
  for l in range(line1, line2)

    if kw.lines[l][0] ==? '$'
      continue
    endif

    var cols = kw.lines[l]->Split(kw.layout[l]->mapnew((_, val) => val.len))
 
    # loop over columns
    for i in cols->len()->range()
      var ll = kw.layout[l][i] # line layout
      # element ids
      if ll.header == 'eid'
        cols[i] = str2nr(cols[i]) + eoffs
        cols[i] = cols[i]->printf('%' .. ll.len .. 'd')
      # part ids
      elseif ll.header == 'pid'
        var id = cols[i]->str2nr()
        if id > 0
          cols[i] = (id + poffs)->printf('%' .. ll.len .. 'd')
        endif
      # node ids
      elseif ll.header == 'nid' || ll.header =~? '^n\d\+$'
        var id = cols[i]->str2nr()
        if id > 0
          cols[i] = (id + noffs)->printf('%' .. ll.len .. 'd')
        endif
      # set ids
      elseif ll.header == 'sid' || ll.header =~? '^col\d\+$'
        var id = cols[i]->str2nr()
        if id > 0
          cols[i] = (id + ioffs)->printf('%' .. ll.len .. 'd')
        endif
      endif
    endfor

    kw.lines[l] = cols->join('')->trim(' ', 2)

  endfor

  # write back keyword
  setline(kw.FIRST, kw.lines[0])
  silent execute ':' .. (kw.FIRST + 1) .. ',' .. kw.LAST .. 'delete _'
  append(kw.FIRST, kw.lines[1 : ])

enddef

"-------------------------------------EOF---------------------------------------
