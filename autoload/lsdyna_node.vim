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

let s:format = '.6g'
if !exists('s:cdo_count')
  let s:cdo_count = 0
endif
if !exists('s:nodes')
  let s:nodes = {}
endif

function lsdyna_node#Node(what, range, line1, line2, ...)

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

  if kw.hide
    return
  endif

  call kw._Autodetect()
  call kw.Layout(kw)

  if a:range == 0 " all kword lines
    let line1 = 0
    let line2 = kw.LAST - kw.FIRST
  else " selected lines
    let line1 = a:line1 - kw.FIRST
    let line2 = a:line2 - kw.FIRST
  endif

  if a:what ==? 'translate'
    call s:Translate([line1, line2] + a:000, kw)
  elseif a:what ==? 'scale'
    call s:Scale([line1, line2] + a:000, kw)
  elseif a:what ==? 'mirror'
    call s:Mirror([line1, line2] + a:000, kw)
  elseif a:what ==? 'replace'
    call s:Replace([line1, line2] + a:000, kw)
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

def s:Translate(args: list<any>, kw: dict<any>)

  #-----------------------------------------------------------------------------
  # Function to translate node coordinates.
  #
  # Arguments:
  # - args : function arguments
  #   args[0] : command range flag
  #   args[1] : first line of selection
  #   args[2] : last line of selection
  # - kw   : keyword object
  #-----------------------------------------------------------------------------

  var Split = function('lsdyna_common#Split')

  var line1 = args[0]
  var line2 = args[1]
  var tx = args[2]->str2float()
  var ty = args[3]->str2float()
  var tz = args[4]->str2float()

  # each line under *NODE has the same layout so I can take it only one time
  # I assume last line is always dataline with coordinates
  var lens = kw.layout[-1]->mapnew((_, val) => val.len)

  for l in range(line1, line2)

    if kw.lines[l][0] ==? '$' || kw.lines[l][0] ==? '*'
      continue
    endif

    #var lens = kw.layout[l]->mapnew((_, val) => val.len)
    var cols = kw.lines[l]->Split(lens)

    cols[1] = (tx + str2float(cols[1]))->printf('%' .. lens[1] .. s:format)
    cols[2] = (ty + str2float(cols[2]))->printf('%' .. lens[2] .. s:format)
    cols[3] = (tz + str2float(cols[3]))->printf('%' .. lens[3] .. s:format)

    kw.lines[l] = cols->join('')->trim(' ', 2)

  endfor

enddef

"-------------------------------------------------------------------------------

def s:Scale(args: list<any>, kw: dict<any>)

  #-----------------------------------------------------------------------------
  # Function to scale node coordinates.
  #
  # Arguments:
  # - args : function arguments
  #   args[0] : command range flag
  #   args[1] : first line of selection
  #   args[2] : last line of selection
  # - kw   : keyword object
  #-----------------------------------------------------------------------------

  var Split = function('lsdyna_common#Split')

  var line1 = args[0]
  var line2 = args[1]
  var sx = args[2]->str2float()
  var sy = args[3]->str2float()
  var sz = args[4]->str2float()

  # each line under *NODE has the same layout so I can take it only one time
  # I assume last line is always dataline with coordinates
  var lens = kw.layout[-1]->mapnew((_, val) => val.len)

  for l in range(line1, line2)

    if kw.lines[l][0] ==? '$' || kw.lines[l][0] ==? '*'
      continue
    endif

    #var lens = kw.layout[l]->mapnew((_, val) => val.len)
    var cols = kw.lines[l]->Split(lens)

    cols[1] = (sx * str2float(cols[1]))->printf('%' .. lens[1] .. s:format)
    cols[2] = (sy * str2float(cols[2]))->printf('%' .. lens[2] .. s:format)
    cols[3] = (sz * str2float(cols[3]))->printf('%' .. lens[3] .. s:format)

    kw.lines[l] = cols->join('')->trim(' ', 2)

  endfor

enddef

"-------------------------------------------------------------------------------

def s:Mirror(args: list<any>, kw: dict<any>)

  #-----------------------------------------------------------------------------
  # Function to mirror node coordinates.
  #
  # Arguments:
  # - args : function arguments
  #   args[0] : command range flag
  #   args[1] : first line of selection
  #   args[2] : last line of selection
  # - kw   : keyword object
  #-----------------------------------------------------------------------------

  var Split = function('lsdyna_common#Split')

  var line1  = args[0]
  var line2  = args[1]
  var plane  = args[2]
  var origin = args->get(3, '0.0')->str2float()

  # z,y,z coord update?
  var c: number
  if plane ==? "x" || plane ==? "yz" || plane ==? "zy"
    c = 1
  elseif plane ==? "y" || plane ==? "xz" || plane ==? "zx"
    c = 2
  elseif plane ==? "z" || plane ==? "xy" || plane ==? "yz"
    c = 3
  endif

  # each line under *NODE has the same layout so I can take it only one time
  # I assume last line is always dataline with coordinates
  var lens = kw.layout[-1]->mapnew((_, val) => val.len)

  for l in range(line1, line2)

    if kw.lines[l][0] ==? '$' || kw.lines[l][0] ==? '*'
      continue
    endif

    var cols = kw.lines[l]->Split(lens)
    cols[c] = (origin - (str2float(cols[c]) - origin))->printf('%' .. lens[1] .. s:format)
    kw.lines[l] = cols->join('')->trim(' ', 2)

  endfor

enddef

"-------------------------------------------------------------------------------

def s:Replace(args: list<any>, kw: dict<any>)

  s:cdo_count += 1

  # using reference with static type is much faster than using script variable
  # from legacy script in vim9 script
  var lnodes: dict<list<string>> = s:nodes

  var Split = function('lsdyna_common#Split')

  var file: string
  var offs: number
  var line1: number
  var line2: number
  if len(args) == 3
    line1 = args[0]
    line2 = args[1]
    file  = args[2]
    offs  = 0
  elseif len(args) == 4
    line1 = args[0]
    line2 = args[1]
    offs  = args[2]->str2nr()
    file  = args[3]
  endif

  # clean up path
  # 1. vimgrep does not work with ""
  file = substitute(file, '"', '', 'g')
  # 2. <f-args> replace every '\\' with '\' in unc path, see :help <f-args>
  if file[0] == '\'
    file = '\' .. file
  endif

  #-----------------------------------------------------------------------------

  if s:cdo_count == 1 # in case of :cdo source nodes are read only once

    setlocal shortmess+=A

    execute 'noautocmd silent! vimgrep /\c^*NODE\( [%+]\)\?\s*$/j ' .. file

    for item in getqflist()

      var kword = lsdyna_parser#Keyword({'lnum': item.lnum, 'bufnr': item.bufnr})

      var layout = [8, 24, 40, 56, 64, 72]
      if kword.name =~? '%'
        layout = [10, 26, 42, 58, 68, 78]
      elseif kword.name =~? '+'
        layout = [20, 40, 60, 80, 100, 120]
      endif

      for l in kword.lines->len()->range()
        if kword.lines[l][0] =~? '[*$]'
          continue
        endif
        var nid = kword.lines[l][        0 : layout[0] - 1]->str2nr()
        var x   = kword.lines[l][layout[0] : layout[1] - 1]
        var y   = kword.lines[l][layout[1] : layout[2] - 1]
        var z   = kword.lines[l][layout[2] : layout[3] - 1]
        #var tc  = cols[4]->str2nr()
        #var rc  = cols[5]->str2nr()
        lnodes[nid + offs] = [x, y, z]
      endfor

    endfor

    # vimgrep set new qflist so I must go back to previous one !!!
    silent! colder

    echo 'Scanning input file (' .. file .. ') ...'
    echo ' ... ' .. len(lnodes) .. " nodes found."

     setlocal shortmess-=A
   endif
   #-----------------------------------------------------------------------------

   echo 'Scanning current file (*NODE, line ' .. kw.FIRST .. ') ...'

   var ncount1 = 0
   var ncount2 = 0

   var layout = [8, 16, 16, 16, 8, 8]
   if kw.name =~? '%'
     layout = [10, 16, 16, 16, 10, 10]
   elseif kw.name =~? '+'
     layout = [20, 20, 20, 20, 20, 20]
   endif

   var strfmt = '%' .. layout[1] .. s:format

   for l in range(line1, line2)

     if kw.lines[l][0] =~? '[*$]'
       continue
     endif

     ncount1 += 1

     var nid = kw.lines[l][0 : layout[0] - 1]->str2nr()
     if has_key(lnodes, nid)
       var n = nid->printf('%' .. layout[0] .. 'd')
       var coord = lnodes[nid]
       var x = coord[0]->str2float()->printf(strfmt)
       var y = coord[1]->str2float()->printf(strfmt)
       var z = coord[2]->str2float()->printf(strfmt)
       kw.lines[l] = [n, x, y, z]->join('')
       ncount2 += 1
     endif

   endfor

   echo ' ... ' .. ncount1 .. ' nodes found.'
   echo ' ... ' .. ncount2 .. ' nodes replaced.'
   echo 'Done.'

   # last function call
   if exists('g:lsdyna_cdo_count_max') && s:cdo_count == g:lsdyna_cdo_count_max
     s:cdo_count = 0
     s:nodes = {}
   endif

enddef

