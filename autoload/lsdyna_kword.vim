"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  04.09.2022
"
"-------------------------------------------------------------------------------

"-------------------------------------------------------------------------------

function lsdyna_kword#Kword(what, range, line1, line2, ...)

  "-----------------------------------------------------------------------------
  " Wrapper to kword fuctions
  "
  " Arguments:
  " - a:what   : function name
  " - a:range  : command range flag
  " - a:line1  : first line of selection
  " - a:line2  : last line of selection
  " - a:000    : command argument list
  "-----------------------------------------------------------------------------

  cclose

  let kw = lsdyna_parser#Keyword({})
  call kw._Autodetect()
  call kw.Layout(kw)

  if a:range == 0 " all kword lines
    let line1 = 0
    let line2 = kw.LAST - kw.FIRST
  else " selected lines
    let line1 = a:line1 - kw.FIRST
    let line2 = a:line2 - kw.FIRST
  endif

  if a:what ==? 'set'
    call s:Set([line1, line2] + a:000, kw)
    call setline(kw.FIRST, kw.lines)
  elseif a:what ==? 'format'
    call s:Format([line1, line2] + a:000, kw)
    call setline(kw.FIRST, kw.lines)
  elseif a:what ==? 'encrypt'
    call s:Encrypt([line1, line2] + a:000, kw)
  endif

endfunction

"-------------------------------------------------------------------------------

def s:Set(args: list<any>, kw: dict<any>): void

  #-----------------------------------------------------------------------------
  # Function to set any field in ls-dyna keyword base on layout.
  #
  # Arguments:
  # args : control arguments
  #        args[0] - first line of execution
  #        args[1] - last line of execution
  #        args[2] - field header
  #        args[3] - new field value
  #        args[4] - old field value (optional)
  #   kw : full keyword object
  #
  #-----------------------------------------------------------------------------

  var Join  = function('lsdyna_common#Join')
  var Split = function('lsdyna_common#Split')
  var Print = function('lsdyna_common#Print')

  var line1   = args[0]
  var line2   = args[1]
  var hname   = args[2]
  var hvalnew = args[-1]->split('->')[-1]
  var hvalold = args[-1]->split('->')->len() == 2 ? args[-1]->split('->')[0] : ''

  # compare and evaluation flags
  var eval = hvalnew =~? '@' ? v:true : v:false
  var comp = empty(hvalold) ? v:false : v:true

  #-----------------------------------------------------------------------------
  if !eval && !comp

    for lnum in range(line1, line2)
      if kw.lines[lnum][0] ==? '$'
        continue
      endif
      var cols = kw.lines[lnum]->Split(kw.layout[lnum]->mapnew((_, val) => val.len)) 
      for c in cols->len()->range()
        var varf = kw.layout[lnum][c]
        if varf.header ==? hname
          cols[c] = hvalnew->printf('%' .. varf.len .. 's')
          kw.lines[lnum] = cols->join('')->trim(' ', 2)
          break
        endif
      endfor
    endfor

  #-----------------------------------------------------------------------------
  elseif comp && !eval

    for lnum in range(line1, line2)
      if kw.lines[lnum][0] ==? '$'
        continue
      endif
      var cols = kw.lines[lnum]->Split(kw.layout[lnum]->mapnew((_, val) => val.len)) 
      for c in cols->len()->range()
        var varf = kw.layout[lnum][c]
        if varf.header ==? hname 
          # convert values depend of type
          var vold: any
          var vnew: any
          if varf.type ==? 'I'
            vold = cols[c]->str2nr()
            vnew = hvalold->str2nr()
          elseif varf.type ==? 'F'
            vold = cols[c]->str2float()
            vnew = hvalold->str2float()
          else
            vold = cols[c]->trim()
            vnew = hvalold->trim()
          endif
          # compare values
          if vold == vnew
            cols[c] = hvalnew->printf('%' .. varf.len .. 's')
            kw.lines[lnum] = cols->join('')->trim(' ', 2)
            break
          endif
        endif
      endfor
    endfor

  #-----------------------------------------------------------------------------
  elseif !comp && eval

    for lnum in range(line1, line2)
      if kw.lines[lnum][0] ==? '$'
        continue
      endif
      var cols = kw.lines[lnum]->Split(kw.layout[lnum]->mapnew((_, val) => val.len)) 
      for c in cols->len()->range()
        var varf = kw.layout[lnum][c]
        if varf.header ==? hname
          cols[c] = hvalnew
                    ->substitute('@', cols[c], 'g')
                    ->s:EvalLegacy() # vim9 eval() is very strictly with syntax ('1*4' -> error, '1 * 4' -> ok)
                    ->Print(varf)
          kw.lines[lnum] = cols->join('')->trim(' ', 2)
          break
        endif
      endfor
    endfor

  #-----------------------------------------------------------------------------
  elseif comp && eval 

    for lnum in range(line1, line2)
      if kw.lines[lnum][0] ==? '$'
        continue
      endif
      var cols = kw.lines[lnum]->Split(kw.layout[lnum]->mapnew((_, val) => val.len)) 
      for c in cols->len()->range()
        var varf = kw.layout[lnum][c]
        if varf.header ==? hname 
          # convert values depend of type
          var vold: any
          var vnew: any
          if varf.type ==? 'I'
            vold = cols[c]->str2nr()
            vnew = hvalold->str2nr()
          elseif varf.type ==? 'F'
            vold = cols[c]->str2float()
            vnew = hvalold->str2float()
          else
            vold = cols[c]->trim()
            vnew = hvalold->trim()
          endif
          # compare values
          if vold == vnew
            cols[c] = hvalnew
                      ->substitute('@', cols[c], 'g')
                      ->s:EvalLegacy() # vim9 eval() is very strictly with syntax ('1*4' -> error, '1 * 4' -> ok)
                      ->Print(varf)
            kw.lines[lnum] = cols->join('')->trim(' ', 2)
            break
          endif
        endif
      endfor
    endfor

  endif

enddef
function s:EvalLegacy(str)
  return eval(a:str)
endfunction

"-------------------------------------------------------------------------------

def s:Format(args: list<any>, kw: dict<any>)

  #-----------------------------------------------------------------------------
  # Function to format element lines.
  #
  # Arguments:
  # - args : function arguments
  #   args[0] : command range flag
  #   args[1] : first line of selection
  #   args[2] : last line of selection
  #   args[3] : format
  # - kw   : keyword object
  #-----------------------------------------------------------------------------

  var Split  = function('lsdyna_common#Split')

  var line1 = args[0]
  var line2 = args[1]

  # set column width
  var format = args->get(2, '')
  if format == '%'
    kw.lines[0] = kw.lines[0]->trim() .. ' %'
  elseif format == '+'
    kw.lines[0] = kw.lines[0]->trim() .. ' +'
  endif

  # lines loop
  for l in range(line1, line2)

    if kw.lines[l][0] ==? '$'
      continue
    endif

    var cols = kw.lines[l]->Split(kw.layout[l]->mapnew((_, val) => val.len))

    if format == '%'
      for c in range(cols->len())
        if kw.layout[l][c].type ==? 'I'
          cols[c] = cols[c]->trim()->printf('%10s')
        endif
      endfor
      kw.lines[l] = cols->join('')->trim(' ', 2)
    elseif format == '+'
      for c in range(cols->len())
        cols[c] = cols[c]->trim()->printf('%20s')
      endfor
      kw.lines[l] = cols->join('')->trim(' ', 2)
    endif

  endfor

enddef

"-------------------------------------------------------------------------------

def s:Encrypt(args: list<any>, kw: dict<any>)

  #-----------------------------------------------------------------------------
  # Function to encrypt keyword lines.
  #
  # Arguments:
  # - args : function arguments
  #   args[0] : first line of selection
  #   args[1] : last line of selection
  #   args[2] : '--date'
  #   args[3] : vendor date
  # - kw   : keyword object
  #-----------------------------------------------------------------------------

  cclose

  var line1 = args[0] + kw.FIRST
  var line2 = args[1] + kw.FIRST

  # read configuration from command line
  var config_date    = ''
  var config_comment = g:lsdynaEncryptComment
  var i = 2
  while i < len(args)
    if args[i] ==# '--date'
      config_date = args[i + 1]
      i += 2
      continue
    elseif args[i] ==# '--comment'
      config_comment = args[i + 1]
      i += 2
      continue
    endif
    i += 1
  endwhile

  # update gpg command
  var lsdynaEncryptCommand_old = g:lsdynaEncryptCommand
  lsdyna_encryption#UpdateCommand(config_date, config_comment)

  # select and encrypt lines
  var lines_for_encrypt = getline(line1, line2)
  if !empty(config_date)
    lines_for_encrypt += lsdyna_encryption#VendorBlock(config_date, config_comment)
  endif
  var lines_after_encrypt = lsdyna_encryption#Encrypt(lines_for_encrypt)

  setlocal nofoldenable
  silent execute ':' .. line1 .. ',' .. line2 .. 'delete _'
  setlocal foldenable

  append(line1 - 1, lines_after_encrypt)

  # restore encryption command
  g:lsdynaEncryptCommand = lsdynaEncryptCommand_old

enddef

"-------------------------------------------------------------------------------

function! lsdyna_kword#Layout(mode) abort

  cclose

  if a:mode =~? 'print'

    let kw = lsdyna_parser#Keyword({})
    call kw._Autodetect()
    call kw.Layout(kw)
    call kw.Header()
    "call kw.Delete()
    "call kw.Write()
    call setline(kw.FIRST, kw.lines[0])
    silent execute kw.FIRST + 1 .. ',' .. kw.LAST .. 'delete _'
    call append(kw.FIRST, kw.lines[1:])

  elseif a:mode =~? 'peek'

    if !exists('b:lsdyna_peekheader') || b:lsdyna_peekheader == v:false
      let b:lsdyna_peekheader = v:true
      augroup lsdyna-peekHeader
        autocmd!
        autocmd CursorMoved * call s:PeekHeader()
      augroup END
      silent call s:PeekHeader()
      echo 'LsKwordLayout peek turn on.'
    else
      call popup_close(b:winid_layout_peek)
      let b:lsdyna_peekheader = v:false
      autocmd! lsdyna-peekHeader
      echo 'LsKwordLayout peek turn off.'
    endif

  endif

endfunction

"-------------------------------------------------------------------------------

function! s:PeekHeader() abort

  if !exists('b:peek_line')
    let b:peek_line = -1
  endif

  "----------------------------------------------------------------------------
  " do nothing guards

  " not lsdyna filetype
  if &filetype !=? 'lsdyna'
    return
  endif

  " the same line
  if line('.') == b:peek_line
    return
  endif
  " command line
  if getline('.')[0] =~ '[*$]'
    let b:peek_line = line('.')
    return
  endif

  "----------------------------------------------------------------------------

  let b:peek_line = line('.')

  let kw = lsdyna_parser#Keyword({})
  call kw._Autodetect()
  call kw.Layout(kw)
  let text = ''
  for col in kw.layout->get(line('.')-kw.FIRST, [])
    let text ..= col.header->printf('%'..col.len..'s')
  endfor

  let b:winid_layout_peek = popup_create(text, #{
       \ line:'cursor-1',
       \ col:1,
       \ pos:'botleft',
       \ moved:[line('.'),0,256],
       \ highlight:'CursorLine',
       \ minwidth:80,
       \})

endfunction

"-------------------------------------EOF---------------------------------------
