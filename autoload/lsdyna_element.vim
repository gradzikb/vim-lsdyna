"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  21.08.2022
"
"-------------------------------------------------------------------------------

function lsdyna_element#Element(what, range, line1, line2, ...)

  "-----------------------------------------------------------------------------
  " Wrapper to all element fuctions
  "
  " Arguments:
  " - a:what   : function name
  " - a:range  : command range flag
  " - a:line1  : first line of selection
  " - a:line2  : last line of selection
  "-----------------------------------------------------------------------------

  cclose

  let kw = lsdyna_parser#Keyword({})
  call kw._Autodetect()
  call kw.Layout(kw)

  if a:what ==? 'reverse'
    call s:ReverseNormals([a:range, a:line1, a:line2], kw)
  elseif a:what ==? 'sort'
    call s:Sort([a:range, a:line1, a:line2] + a:000, kw)
  endif

  " I must not delete 1st line so :cdo command does lost track of keyword
  " position !
  " call kw.Delete()
  " call kw.Write()

  call setline(kw.FIRST, kw.lines[0])
  silent execute kw.FIRST + 1 .. ',' .. kw.LAST .. 'delete _'
  call append(kw.FIRST, kw.lines[1:])


endfunction

"-------------------------------------------------------------------------------

def s:ReverseNormals(args: list<any>, kw: dict<any>)

  #-----------------------------------------------------------------------------
  # Function to revers element normals.
  #
  # Arguments:
  # - args : function arguments
  #   args[0] : command range flag
  #   args[1] : first line of selection
  #   args[2] : last line of selection
  # - kw   : keyword object
  #-----------------------------------------------------------------------------

  var Split = function('lsdyna_common#Split')

  # set lines and offset to keyword local lines numbers
  var line1 = args[1] - kw.FIRST
  var line2 = args[2] - kw.FIRST
  if args[0] == 0 # if no range take whole keyword
    line1 = kw.FIRST - kw.FIRST
    line2 = kw.LAST  - kw.FIRST
  endif

  # loop over elements to reveres normals
  for l in range(line1, line2)

    if kw.lines[l][0] ==? '$'
      continue
    endif

    var np = [] # node position in line
    var cols = kw.lines[l]->Split(kw.layout[l]->mapnew((_, val) => val.len)) 
    # find nodes n1-n4 and save their column position in line
    for c in len(cols)->range()
      if kw.layout[l][c].header =~? '^n[1-4]$'  
        add(np, c)
      endif
    endfor

    if len(np) == 4 # this will skip lines w/o nodes
      # tria elements
      if str2nr(cols[np[2]]) == str2nr(cols[np[3]]) || str2nr(cols[np[3]]) == 0
        # swap 2nd and 3th node id, 4th is set to 3rd
        var n2 = cols[np[1]]
        cols[np[1]] = cols[np[2]]
        cols[np[2]] = n2
        cols[np[3]] = n2
      # quad elements
      else
        # swap 2nd and 4th node id
        var n2 = cols[np[1]]
        cols[np[1]] = cols[np[3]]
        cols[np[3]] = n2
      endif
      kw.lines[l] = cols->join('')->trim(' ', 2)
    endif
    
  endfor

enddef

"-------------------------------------------------------------------------------

def s:Sort(args: list<any>, kw: dict<any>)

  #-----------------------------------------------------------------------------
  # Function sort element lines
  #
  # Arguments:
  # - args : function arguments
  #   args[0] : command range flag
  #   args[1] : first line of selection
  #   args[2] : last line of selection
  #   args[3:]: pid ids
  # - kw   : keyword object
  #-----------------------------------------------------------------------------

  var Split  = function('lsdyna_common#Split')
  var Haskey = function('lsdyna_common#Has_key')

  # set lines and offset to keyword local lines numbers
  var line1 = args[1] - kw.FIRST
  var line2 = args[2] - kw.FIRST
  if args[0] == 0 # if no range take whole keyword
    line1 = kw.FIRST - kw.FIRST
    line2 = kw.LAST  - kw.FIRST
  endif

  #-----------------------------------------------------------------------------
  # collect elements base on pid
  var elems = {}
  var pid: string
  for l in range(line1, line2)

    if kw.lines[l][0] ==? '$'
      continue
    endif

    var col = kw.layout[l]->Haskey('pid') # col id with pid header
    # line with pid
    if col > 0
      pid = kw.lines[l]->Split(kw.layout[l]->mapnew((_, v) => v.len))[col]->trim()
      if !has_key(elems, pid)
        elems[pid] = []
      endif
      add(elems[pid], kw.lines[l])
    # line without pid    
    else
      if has_key(elems, pid)
        add(elems[pid], kw.lines[l])
      endif
    endif

  endfor

  #-----------------------------------------------------------------------------
  # write all sorted lines
  var newlines = [kw.lines[0]]
  for id in sort(elems->keys())
    add(newlines, '$ pid : ' .. id)
    extend(newlines, elems[id]) 
  endfor
  kw.lines = newlines

enddef

"-------------------------------------EOF---------------------------------------
