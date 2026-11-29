"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  18th July 2019
"
"-------------------------------------------------------------------------------
"
" v1.0.0
"   - initial version
"
"-------------------------------------------------------------------------------

function! lsdyna_encryption#Encrypt(lines)

  "-----------------------------------------------------------------------------
  " Function to encrypt selected lines.
  "
  " Arguments:
  " - a:lines  : list of lines for encryption
  " Return:
  " - None
  "-----------------------------------------------------------------------------

  " create temporary file
  let file = tempname()

  " write lines to temporary file and encrypt it
  call writefile(a:lines, file)
  silent execute 'silent !' . g:lsdynaEncryptCommand . " " . file
  let encrypt_lines = readfile(file.'.asc')

  " remove temporary files
  call delete(file)
  call delete(file.'.asc')

  return encrypt_lines

endfunction

"-------------------------------------------------------------------------------

function! lsdyna_encryption#read_rules(path, flag)

  "-----------------------------------------------------------------------------
  " Function to read encryption profile file.
  "
  " Arguments:
  " - path (string) : encryption rule string or profile file
  " - flag (string) : "cmd_arg" : profile read from command argument
  "                   "file"    : profile read from external file
  " Return:
  " - kw_to_encrypt (dict) : encryption rules
  "-----------------------------------------------------------------------------

  " read rules from file or command argument
  if a:flag == "file"
      let rules = readfile(glob(a:path))
  elseif a:flag == "cmd_arg"
      let rules = split(a:path,'\s*;\s*')
  endif

  " build up rules dict
  let kw_to_encrypt = {}
  for rule in rules

    " skip comment line
    if rule[0] == "#" | continue | endif
    " skip empty line
    if rule =~? '^\s*$' | continue | endif

    " unpack encryption rule
    let rule = split(rule,'\s*/\s*')
    for kw in split(rule[0],',')
      let part = kw->tolower()->substitute('^\*\?', '*', '') " be sure kw name strt with *
      let mode = get(rule, 1, 'encrypt')->tolower()
      let rstr = get(rule, 2, '')
      " new encryption rule
      let kw_to_encrypt[part] = {'encryption_mode':mode, 'exclude_string':rstr}
    endfor

  endfor

  return kw_to_encrypt

endfunction

"-------------------------------------------------------------------------------

function! lsdyna_encryption#EncryptKeyword(lnum, mode, string, vendor_date, vendor_comment)

  "-----------------------------------------------------------------------------
  " Function to encrypt keyword.
  "
  " Arguments:
  " - a:lnum   : keyword first line number
  " - a:mode   : encryption mode
  " - a:string : exclude string
  " Return:
  " - None
  "-----------------------------------------------------------------------------

  " do nothing if encryption mode is 'skip'
  if a:mode == 'skip'
        echohl WarningMsg | echo '... skipped due to skip flag"' a:string '"' | echohl None
    return
  endif

  " get kword from line a:lnum
  let kword = lsdyna_parser#Keyword(a:lnum, bufnr('%'), 'fnc')

  " if kword include exclude string skip it
  if a:string != ""
    for line in kword.lines[1:]
      if line =~? a:string
        echohl WarningMsg | echo '... skipped due to exclude string "' a:string '"' | echohl None
        return
      endif
    endfor
  endif

  " set first and last line for encryption base on encryption rule
  if a:mode ==? 'encrypt' || a:mode ==? 'encrypt:0'
    let encrypt_lvl = 0
  else
    let encrypt_lvl = str2nr(split(a:mode,'\s*:\s*')[-1])
    if kword.name =~? '_id\|_title\|part'
      let encrypt_lvl += 1
    endif
  endif

  " encrypt keyword and write it back to the file
  call kword.Encrypt(encrypt_lvl, a:vendor_date, a:vendor_comment)
  call kword.Delete()
  call kword.Write(kword.first-1)

endfunction

"-------------------------------------------------------------------------------

function! lsdyna_encryption#EncryptFile(...)

  "-----------------------------------------------------------------------------
  " Function to encrypt the file base on encryption rules.
  "
  " Arguments:
  " - None
  " Return:
  " - None
  "-----------------------------------------------------------------------------

  " check do I have any arguments
  if a:0 == 0
    echo "LsEncryptFile command error! Required command argument missed."
    return
  endif

  " default configuration
  let config_date    = ''
  let config_comment = g:lsdynaEncryptComment
  let config_nocopy = v:false

  " read configuration from encryption rules file
  let i = 0
  while i < a:0
    if a:000[i] ==# '--file'
      for line in readfile(glob(a:000[i+1]))
        if line =~? '^--date'
           let config_date = line[7:]
        elseif line =~? '^--comment'
           let config_comment = line[10:]
        elseif line =~? '^--nocopy'
           let config_nocopy = v:true
        endif
      endfor
      break
    endif
    let i += 1
  endwhile

  " read configuration from command line
  let i = 0
  while i < a:0
    if a:000[i] ==# '--date'
      let config_date = a:000[i+1]
      let i += 2
    elseif a:000[i] ==# '--comment'
      let config_comment = a:000[i+1]
      let i += 2
    elseif a:000[i] ==# '--nocopy'
        let config_nocopy = v:true
      let i += 1
    elseif a:000[i] ==# '--file'
      let kw_to_encrypt = lsdyna_encryption#read_rules(a:000[i+1], "file")
      let i += 2
    else
      let kw_to_encrypt = lsdyna_encryption#read_rules(join(a:000[i:]), "cmd_arg")
      break
    endif
  endwhile

  " update gpg command
  let lsdynaEncryptCommand_old = g:lsdynaEncryptCommand " I need to restore original command in case LsEncryptFile is used another time
  call lsdyna_encryption#UpdateCommand(config_date, config_comment)

  " avoid more message stop when list of encrypted keywords is long
  let more_old = &more
  setlocal nomore

  " main loop to find all keywords and encrypt them respect to the rules
  call cursor(1,1)
  while v:true

    " find keyword for encryption
    let kwName_lnum = search('^*', 'cW')
    if kwName_lnum == 0 || kwName_lnum == line("$") | break | endif
    let kwName = getline(kwName_lnum)

    " find encryption rule for specific keyword
    " reverse sorting is used to check *DEFINE_CURVE before *DEFINE_
    for key in reverse(sort(keys(kw_to_encrypt)))
      if kwName =~ '^' . key
        echo "Encryption" kwName "on line" kwName_lnum
        let encryption_mode = kw_to_encrypt[key]['encryption_mode']
        let exclude_string = kw_to_encrypt[key]['exclude_string']
        call lsdyna_encryption#EncryptKeyword(kwName_lnum, encryption_mode, exclude_string, config_date, config_comment)
        break
      endif
    endfor

    " move to next line so I can search next keyword in the file
    call cursor(kwName_lnum+1, 0)

  endwhile

  " restore more option
  let &more = more_old
  let g:lsdynaEncryptCommand = lsdynaEncryptCommand_old

  if !config_nocopy
    let fname = fnamemodify(expand('%'), ':t:r') .. '_enc.' .. fnamemodify(expand('%'), ':e')
    execute 'saveas' fname
  endif

endfunction

"-------------------------------------------------------------------------------

function! lsdyna_encryption#VendorBlock(date, comment)

  let vendorBlock  = ['*VENDOR_BEGIN']
  let vendorBlock += ['DATE      ' .. a:date]
  if !empty(a:comment)
    let vendorBlock += [a:comment]
  endif
  let vendorBlock += ['*VENDOR_END']

  return vendorBlock

endfunction

"-------------------------------------------------------------------------------

function! lsdyna_encryption#UpdateCommand(date, comment)

  if !empty(a:comment)
    let g:lsdynaEncryptCommand ..= ' --comment "' .. a:comment .. '"'
  endif
  if !empty(a:date)
    let g:lsdynaEncryptCommand ..= ' --comment "Expiration date (MM/DD/YYYY) ' .. a:date .. '"'
  endif

endfunction

"-------------------------------------------------------------------------------

function! lsdyna_encryption#DefineCurve(datalines)

    "-----------------------------------------------------------------------------
    " Function to format x & y datalines. Add 10 space in front of line.
    " Workaround for encryption bug in Ls-dyna.
    "-----------------------------------------------------------------------------

    let datalines = a:datalines " I am not allow overwrite a: variable
    for i in range(datalines[0]=~?'TITLE'?3:2, len(datalines)-1, 1)
        if match(datalines[i], ',') == -1
            " fixed format line -> change into free format and add 10 space suffix
            let datalines[i] = repeat(' ', 10) .. trim(datalines[i][0:19]) .. ',' .. trim(datalines[i][20:39])
        else
            " free format line -> add 10 space suffix
            let datalines[i] = repeat(' ', 10) .. datalines[i]
        endif
    endfor
    return datalines

endfunction

"-------------------------------------EOF---------------------------------------
