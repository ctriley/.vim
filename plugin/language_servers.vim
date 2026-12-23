" Completion, go-to-definition, diagnostics and formatting for Python,
" TypeScript/JavaScript and Rust, using pack/plugins/start/lsp (:help lsp).
"
" Servers are registered when the first file of a language is opened. They come
" from that file's project (.venv, node_modules) so versions match its lockfile,
" or else from $PATH. Anything not installed is skipped. The first project
" opened decides the versions, so use one Vim per project.

if !has('vim9script') || v:version < 900 || exists('g:loaded_language_servers')
    finish
endif
let g:loaded_language_servers = 1

" Project names live in local.vim, which isn't in Git. See README.md.
runtime local.vim
let s:format_on_save = get(g:, 'format_on_save_projects', [])
let s:no_default_features = get(g:, 'rust_no_default_features_projects', [])

let g:lsp_options = #{
    \ ignoreMissingServer: v:true,
    \ showDiagOnStatusLine: v:true,
    \ }

let s:formatters = {}

" Whether the current file is under a folder whose name starts with one of these.
function! s:InProject(names) abort
    let path = expand('%:p')
    for name in a:names
        if stridx(path, '/' .. name) >= 0
            return 1
        endif
    endfor
    return 0
endfunction

" A repository could ship its own .venv or node_modules, and opening a file
" shouldn't run that. Tools you installed yourself are ignored by Git.
function! s:IsInstalled(dir, tool) abort
    for path in [a:dir, a:tool]
        call system('git -C ' .. shellescape(fnamemodify(a:dir, ':h'))
            \ .. ' check-ignore -q -- ' .. shellescape(path))
        if v:shell_error == 0
            return 1
        endif
    endfor
    return 0
endfunction

" Path of a tool in the current file's project, else on $PATH, else ''.
function! s:FindTool(name, bin) abort
    let start = escape(expand('%:p:h'), ' ,;\') .. ';'
    let tool = findfile(a:bin .. '/' .. a:name, start)
    if !empty(tool)
        let tool = fnamemodify(tool, ':p')
        if executable(tool) && s:IsInstalled(fnamemodify(tool, ':h:h'), tool)
            return tool
        endif
    endif
    return exepath(a:name)
endfunction

" The first of these files found above the current file marks the project root.
function! s:Root(markers) abort
    let start = escape(expand('%:p:h'), ' ,;\') .. ';'
    for marker in a:markers
        if !empty(findfile(marker, start))
            return [marker]
        endif
    endfor
    return []
endfunction

function! s:Add(server) abort
    if !empty(a:server.path)
        call LspAddServer([a:server])
        if get(get(a:server, 'features', {}), 'documentFormatting', v:false)
            for ft in a:server.filetype
                let s:formatters[ft] = 1
            endfor
        endif
    endif
endfunction

" Pyrefly for types and navigation, Ruff for linting and formatting.
function! s:SetupPython() abort
    let root = s:Root(['uv.lock', 'pyproject.toml', 'setup.py'])
    call s:Add(#{name: 'pyrefly', filetype: ['python'], rootSearch: root,
        \ path: s:FindTool('pyrefly', '.venv/bin'), args: ['lsp'],
        \ features: #{documentFormatting: v:false}})
    call s:Add(#{name: 'ruff', filetype: ['python'], rootSearch: root,
        \ path: s:FindTool('ruff', '.venv/bin'), args: ['server'],
        \ features: #{documentFormatting: v:true, hover: v:false}})
endfunction

" The project's TypeScript for types and navigation, oxlint and oxfmt for
" linting and formatting.
function! s:SetupTypeScript() abort
    let fts = ['typescript', 'typescriptreact', 'javascript', 'javascriptreact']
    let bin = 'node_modules/.bin'
    let root = s:Root(['pnpm-workspace.yaml', 'pnpm-lock.yaml',
        \ 'package-lock.json', 'yarn.lock', 'bun.lock', 'package.json'])

    let options = #{preferences: #{autoImportFileExcludePatterns:
        \ ['next/router.d.ts', 'next/dist/client/router.d.ts']}}
    let tsc = s:FindTool('tsc', bin)
    let tsserver = fnamemodify(tsc, ':h:h') .. '/typescript/lib/tsserver.js'
    if filereadable(tsserver)
        let options.tsserver = #{path: tsserver}
    endif

    call s:Add(#{name: 'typescript', filetype: fts, rootSearch: root,
        \ path: s:FindTool('typescript-language-server', bin),
        \ args: ['--stdio'], initializationOptions: options,
        \ features: #{documentFormatting: v:false}})
    call s:Add(#{name: 'oxlint', filetype: fts, rootSearch: root,
        \ path: s:FindTool('oxlint', bin), args: ['--lsp']})
    call s:Add(#{name: 'oxfmt', filetype: fts, rootSearch: root,
        \ path: s:FindTool('oxfmt', bin), args: ['--lsp'],
        \ features: #{documentFormatting: v:true}})
endfunction

" rust-analyzer, checking with clippy. It comes from the stable toolchain
" because a pinned one (rust-toolchain.toml) often leaves it out. Building still
" uses the pinned toolchain.
function! s:SetupRust() abort
    " Without the variable, rustup may download a missing toolchain here.
    let rustup = 'env RUSTUP_AUTO_INSTALL=0 '
    let path = trim(system(rustup .. 'rustup which --toolchain stable rust-analyzer'))
    if v:shell_error || !executable(path)
        " Not from rustup, unless this is the stub it leaves on $PATH, which fails.
        call system(rustup .. 'rust-analyzer --version')
        let path = v:shell_error ? '' : exepath('rust-analyzer')
    endif

    let options = #{check: #{command: 'clippy'}, cargo: {}}
    let std = fnamemodify(path, ':h:h') .. '/lib/rustlib/src/rust/library'
    if isdirectory(std)
        let options.cargo.sysrootSrc = std
    endif
    if s:InProject(s:no_default_features)
        let options.cargo.noDefaultFeatures = v:true
    endif

    call s:Add(#{name: 'rust-analyzer', filetype: ['rust'], path: path,
        \ rootSearch: s:Root(['rust-toolchain.toml', 'Cargo.lock', 'Cargo.toml']),
        \ args: [], initializationOptions: options,
        \ features: #{documentFormatting: v:true}})
endfunction

function! s:SetupOnce(language) abort
    execute 'autocmd! language_servers_' .. tolower(a:language)
    if exists('*LspAddServer')
        call s:Setup{a:language}()
    endif
endfunction

function! s:FormatOnSave() abort
    if s:InProject(s:format_on_save) && has_key(s:formatters, &filetype)
        \ && LspServerReady()
        LspFormat
    endif
endfunction

function! s:BufferMappings() abort
    nnoremap <buffer> gd <Cmd>LspGotoDefinition<CR>
    nnoremap <buffer> gy <Cmd>LspGotoTypeDef<CR>
    nnoremap <buffer> gr <Cmd>LspShowReferences<CR>
    nnoremap <buffer> K <Cmd>LspHover<CR>
    nnoremap <buffer> ]d <Cmd>LspDiagNext<CR>
    nnoremap <buffer> [d <Cmd>LspDiagPrev<CR>
    nnoremap <buffer> <Leader>d <Cmd>LspDiagCurrent<CR>
    nnoremap <buffer> <Leader>r <Cmd>LspRename<CR>
    nnoremap <buffer> <Leader>a <Cmd>LspCodeAction<CR>
    nnoremap <buffer> <Leader>f <Cmd>LspFormat<CR>
endfunction

augroup language_servers_python
    autocmd!
    autocmd FileType python call s:SetupOnce('Python')
augroup END
augroup language_servers_typescript
    autocmd!
    autocmd FileType typescript,typescriptreact,javascript,javascriptreact
        \ call s:SetupOnce('TypeScript')
augroup END
augroup language_servers_rust
    autocmd!
    autocmd FileType rust call s:SetupOnce('Rust')
augroup END
augroup language_servers
    autocmd!
    autocmd User LspAttached call s:BufferMappings()
    autocmd BufWritePre * call s:FormatOnSave()
augroup END
