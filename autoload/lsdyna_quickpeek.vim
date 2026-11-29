" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  30.12.2021
" Version:      1.0.0
"
" History of change:
" v1.0.0
"   - Initial version

"-------------------------------------------------------------------------------

let b:winid_ids = -1
let b:winid_duplicates = -1
"let b:popup_items = []
let b:popup_items_display = []

"-------------------------------------------------------------------------------

function! lsdyna_quickpeek#Quickpeek(what, options) abort

  "-----------------------------------------------------------------------------
  " Quickpeek main function.
  "
  " Arguments:
  " - what (string)     : value to peek
  " - inclFlag (string) : flag to search in include files
  "                       ''  : look only in current buffer
  "                       'i' : look in include files
  " Return:
  " - none
  "-----------------------------------------------------------------------------

  let options = {}
  let options.mode     = get(a:options, 'mode', 'n')
  let options.includes = get(a:options, 'includes', 0)

  "-----------------------------------------------------------------------------
  " linewise visual mode

  if options.mode ==# 'V'

    let kword = lsdyna_parser#Keyword({})
    call kword.SubParam()

    let lnum1 = getpos("'<")[1] - kword.FIRST
    let lnum2 = getpos("'>")[1] - kword.FIRST

    call s:QP_popup_create(kword.lines[lnum1 : lnum2], {})

  "-----------------------------------------------------------------------------
  " character/normal mode

  elseif options.mode ==# 'v' || options.mode ==# 'n'

    " keyword name or comment line ... do nothing
    "if getline('.')[0] =~? '[*$]'
    "  return
    "endif

    " in character mode take selected text
    if options.mode ==# 'v'

      let pos1 = getpos("'<")
      let pos2 = getpos("'>")
      let peekValue = getline(pos1[1])[pos1[2]-1 : pos2[2]-1]

    " in normal mode take ls-dyna column under the cursor
    elseif options.mode ==# 'n'

      let kword = lsdyna_parser#Keyword({})
      call kword._Autodetect()
      call kword.Layout(kword)

      " find keyword line and column number for current cursor position
      let lnum = kword.curline - kword.FIRST
      let lens = kword.layout[lnum]->mapnew({_,val -> val.len})
      let cnum = 0 " column number
      let tlen = 0 " totall length
      for len in lens
        let tlen += len
        if kword.curcol <= tlen
          break
        endif
        let cnum += 1
      endfor

      " column string under the cursor
      let Split = function('lsdyna_common#Split')
      let cols = kword.lines[lnum]->Split(lens)
      let peekValue = cols[cnum]

    endif

    let peekValue = peekValue->substitute('[ &<>]', '', 'g')

    "call popup_clear()
    let b:popup_items = []

    "-----------------------------------------------------------------------------
    " peekValue is id number
    if peekValue =~? '^\d\+$'

    " peekValue is parameter name
    elseif peekValue =~? '^\h\w*$'

      " parameter name to look
      let b:popup_items = s:MatchKeywords('parameter', peekValue, options.includes)

      " add line with EVAL value
      for i in range(len(b:popup_items))
        let param = b:popup_items[i]
        if param.ptype ==? 'I'
          let peval = param.peval->str2float()->float2nr()->string()
          let peekValue = peval " if parameter value is integer I am using it later as id to look other keywords
        elseif param.ptype ==? 'R'
          let peval = param.peval->str2float()->printf('%.4g')
          let peekValue = 0
        else
          let peval = param.peval
          let peekValue = 0
        endif  
        call insert(b:popup_items[i].lines, '$ EVAL: '..peval, 0)
      endfor

    " peekValue is expression
    else
      " find all *PARAMETER and build global list
      let g:lsdyna_manager_parameters = {}
      let qfid = lsdyna_vimgrep#Vimgrep('parameter', {}) 
      let kwords = getqflist({'id':qfid, 'items':''}).items
      call map(kwords, {_, kword->lsdyna_parser#Keyword({'lnum':kword.lnum, 'bufnr':kword.bufnr})._Autodetect()})

      let eval = lsdyna_parameter#Eval(peekValue)->str2float()->printf('%.4g')
      call cursor(pos2[1], pos2[2])
      call popup_atcursor(eval, #{
           \ border:[],
           \ moved:'any',
           \ borderchars:['-', '|', '-', '|'],
           \ filter:'QP_popup_filter_Quit',
           \})
      return

    endif

    "-----------------------------------------------------------------------------
    " peek keyword id
    " id to look for
    let peekValue = peekValue->str2nr()->abs()
    
    " not parsed keyword get id 0, I do not want to add them to peek list
    if peekValue != 0
      let peekHeader = s:GetHeader()
      let kwordToLook = get(g:lsdynaLibHeaders, peekHeader, 'part set mat section define')
      let b:popup_items += s:MatchKeywords(kwordToLook, peekValue, options.includes)
    endif

    " add file line in case I am looking over many includes so I know in which
    " include file the kword is
    if options.includes
      for i in range(len(b:popup_items))
        call insert(b:popup_items[i].lines, '$ FILE: '..fnamemodify(b:popup_items[i].file, ':t'), 0)
      endfor
    endif

    " zero ids found --> show message
    if len(b:popup_items) == 0
      call popup_atcursor('No reference found for '..peekValue, #{
           \ border:[],
           \ moved:'any',
           \ borderchars:['-', '|', '-', '|'],
           \ filter:'QP_popup_filter_Quit',
           \})
    " one item found --> display popup window for item in 'b:popup_items'
    elseif len(b:popup_items) == 1
      call QP_popup_display(0,1)
    " many ids found --> display popup menu
    else
      let kword_names = b:popup_items->copy()->map({idx, val->idx+1..'. '..val.name})
      let b:winid_ids = popup_menu(kword_names, #{
           \ border:[0,0,0,0],
           \ callback: 'QP_popup_display',
           \ col:"cursor",
           \ line:"cursor+1",
           \ pos:'topleft',
           \ PopupSelected:'PmenuSel',
           \ })
    endif

  endif

endfunction

"-------------------------------------------------------------------------------

function! QP_popup_display(winid, result) abort

  "-----------------------------------------------------------------------------
  " Callback function for popup menu. Create keyword popup for user selection.
  "-----------------------------------------------------------------------------

  " Cancelling the menu (push ESC) invokes the callback with -1.
  if a:result > 0
    let b:popup_items_display = copy([b:popup_items[a:result-1]]) " save displayed kword
    return s:QP_popup_create(b:popup_items[a:result-1].lines, {})
  endif

  return 0

endfunction

"-------------------------------------------------------------------------------

function! s:QP_popup_create(what, options)

  "-----------------------------------------------------------------------------
  " Function to create lsdyna keyword popup.
  "-----------------------------------------------------------------------------

  " default popup options
  let options = #{
                \ pos:'topleft',
                \ line:"cursor+1",
                \ col:1,
                \ moved:[0,0,0],
                \ minwidth:80,
                \ maxheight:20,
                \ border:[1,1,1,1],
                \ borderchars:['-', '|', '-', '|'],
                \ title:'QuickPeek',
                \ drag:'1',
                \ close:'button',
                \ resize:1,
                \ padding:[0,1,0,1],
                \ filter:'QP_popup_filter',
                \ filtermode:'n',
                \ }

  " overwrite default options
  for option in keys(a:options)
    let options[option] = a:options[option]
  endfor

  let popup_id = popup_create(a:what, options)
  call win_execute(popup_id, 'setlocal syntax=lsdyna')

  return popup_id

endfunction

"-------------------------------------------------------------------------------

function! QP_popup_filter(winid, key) abort

  "-----------------------------------------------------------------------------
  " Filter function for popup menu.
  " <ESC> : close popup
  " <q>   : quite popup
  " <CR>  : jump to preview keyword
  "-----------------------------------------------------------------------------

  if a:key == "\<CR>"
    "if len(b:popup_items_display) == 1
    "  call popup_clear()
    "  let bufnr = b:popup_items_display[0].bufnr
    "  let lnum = b:popup_items_display[0].lnum
    "  silent execute 'buffer' bufnr
    "  call cursor(lnum, 0)
    "elseif len(b:popup_items_display) > 1
    "  let popup_text = b:popup_items_display->copy()->map({idx, val->idx+1..'. '..val.name})
    "  let b:winid_duplicates = popup_menu(popup_text, #{
    "       \ callback: 'QP_popup_display',
    "       \ pos:'topleft',
    "       \ line:"cursor+1",
    "       \ col:"cursor",
    "       \ border:[0,0,0,0],
    "       \ })
    "endif
    call popup_clear()
    let bufnr = b:popup_items_display[0].bufnr
    let lnum = b:popup_items_display[0].lnum
    silent execute 'buffer' bufnr
    call cursor(lnum, 0)
    return 1
  elseif a:key == 'q' || a:key == "\<ESC>"
    call popup_clear()
    return 1
  elseif a:key == 'y'
    let popup_id = popup_list()[0]
    let winID = winbufnr(popup_id)
    let pBuffer = getbufline(winID,1,"$")
    call setreg('+', pBuffer, 'l')
    return 1
  endif
  return 0

endfunction

function! QP_popup_filter_Quit(winid, key) abort
  if a:key == 'q' || a:key == "\<ESC>"
    call popup_clear()
    return 1
  endif
  return 0
endfunction

"-------------------------------------------------------------------------------

function! s:MatchKeywords(kword, id, inclFlag) abort
  "-----------------------------------------------------------------------------
  " Function to match keywords for id or name.
  "
  " Arguments:
  " - kword (string) : keyword name used with vimgrep 'part section mat ...'
  " - id (integer)   : keyword id for search
  " Return:
  " - peekItems (list) : list of kword objects
  "-----------------------------------------------------------------------------

  " look for keywords
  let qfid = lsdyna_vimgrep#Vimgrep(a:kword, #{includes:a:inclFlag})
  let vimgrepList = getqflist({'id':qfid, 'items':0}).items

  " oops ... I found nothing ... goodbye
  "if len(vimgrepList) == 0
  "  return []
  "endif

  " parse keywords
  let kwords = []
  for item in vimgrepList
    let kword = lsdyna_parser#Keyword(item.lnum, item.bufnr, '')._Autodetect()
    call extend(kwords, kword)
  endfor

  " look for matching id
  let peekItems = []
  for kword in kwords
      if kword.id ==? a:id
        call add(peekItems, kword)
      endif
  endfor

  return peekItems

endfunction

"-------------------------------------------------------------------------------

function! s:GetHeader() abort

  "-----------------------------------------------------------------------------
  " Function to find keyword header in line above.
  "
  " Arguments:
  " - None
  " Return:
  " - header (string)
  "-----------------------------------------------------------------------------

  let line = getline('.')

  " do nothing if you are in comment line 
  if line[0] == '$'
    return ''
  endif

  " find comment line backward
  let lnum = search('^\$', 'bnW')
  if !lnum
    return ''
  endif

  " return lsdyna column number, starting from 0
  let dynaColNr = float2nr((virtcol(".")-1)/10)*10
  " 10 width line slice
  let fieldVal = getline(lnum)[dynaColNr : dynaColNr+9]
  " clean up header
  let header = tolower(substitute(fieldVal, "[#$:]\\?\\s*", "", "g"))

  return header

endfunction

"-------------------------------------------------------------------------------
function! lsdyna_quickpeek#PeekHeaderToggle() abort

  if !exists('b:lsdyna_peekheader') || b:lsdyna_peekheader == v:false
    let b:lsdyna_peekheader = v:true
    augroup lsdyna-peekHeader
      autocmd!
      autocmd CursorMoved * call s:PeekHeader()
    augroup END
    silent call s:PeekHeader()
    echo 'Keyword peek on.'
  else
    let b:lsdyna_peekheader = v:false
    autocmd! lsdyna-peekHeader
    echo 'Keyword peek off.'
  endif

endfunction

function! s:PeekHeader() abort

  if !exists('b:peek_line')
    let b:peek_line = -1
  endif

  " do nothing in LsManager window
  if &filetype !=? 'lsdyna'
    return
  endif

  " do nothing if you are still in the same line
  if line('.') == b:peek_line
    return
  endif
 
  " do nothing for comment/keyword line 
  "if getline('.')[0] =~ '[*$]'
  "  let b:peek_line = line('.')
  "  return
  "endif

  let b:peek_line = line('.')

  let kw = lsdyna_parser#Keyword({})
  call kw._Autodetect()
  call kw.Layout(kw)
"call input(kw.layout->string())
  "let rownr = kw.Get(#{rownr:'.'}).rownr
  "let kw_instance = kw._Autodetect()[0]
  "let layout = kw.layout[line('.')-kw.FIRST]
  let text = ''
  for col in kw.layout->get(line('.')-kw.FIRST, [])
    let text ..= col.header->printf('%'..col.len..'s')
  endfor

  call popup_create(text, #{
       \ line:'cursor-1',
       \ col:1,
       \ pos:'botleft',
       \ moved:[line('.'),0,256],
       \ highlight:'CursorLine',
       \ minwidth:80,
       \})

endfunction

"-------------------------------------------------------------------------------
