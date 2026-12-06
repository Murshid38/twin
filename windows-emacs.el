;;; -*- lexical-binding: t; -*-
(setq warning-suppress-types '((files missing-lexical-binding)))

(use-package package
  :ensure nil)

;; TELL EMACS IT IS ALLOWED TO OVERRIDE BUILT-IN PACKAGES
(setq package-install-upgrade-built-in t)

;; Add MELPA to the package archives
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)

;; Initialize the package system (this is typically done once)
(package-initialize)

(unless package-archive-contents
  (package-refresh-contents))

(use-package nerd-icons
  :ensure t)

(use-package multiple-cursors
  :ensure t)

(use-package goto-chg
  :ensure t)

(use-package hydra
  :ensure t)

(use-package transient
  :ensure t)

(use-package magit
  :ensure t
  :bind ("C-x g" . magit-status))

(use-package org-bullets
  :ensure t
  :hook (org-mode . org-bullets-mode))

(use-package doom-themes
  :ensure t
  :config
  ;; Load the theme and confirm it is safe to load
  (load-theme 'doom-feather-dark t)

  ;; Optional: Flash the mode-line on errors instead of ringing a bell
  (doom-themes-visual-bell-config)

  ;; Optional: Corrects org-mode font sizes and formatting to match
  (doom-themes-org-config))

;; ==========================================
;; Universal Font Settings (Zoom-Safe & Frame-Safe)
;; ==========================================
(let ((my-font "Consolas")          ; or whatever (font-family-list) actually returns
      (my-size 15))             ; point size, not the :height units
  (add-to-list 'default-frame-alist
               `(font . ,(format "%s-%d" my-font my-size)))
  ;; keep the relative faces for zoom safety
  (set-face-attribute 'fixed-pitch nil :family my-font :height 1.0)
  (set-face-attribute 'variable-pitch nil :family my-font :height 1.0)
  (set-face-attribute 'help-key-binding nil :family my-font :height 1.0))

(fido-vertical-mode 1)

(with-eval-after-load 'icomplete
  (define-key icomplete-minibuffer-map (kbd "C-j") 'icomplete-fido-exit))

(setq completion-styles '(flex basic))

(setq completion-category-overrides
      '((file (styles partial-completion flex basic))))

(savehist-mode 1)  ; remembers M-x history, minibuffer history

(recentf-mode 1)
(global-set-key (kbd "C-x C-r") #'recentf-open)

(global-set-key (kbd "C-x C-b") #'ibuffer)

(global-set-key (kbd "M-/") #'hippie-expand)

(setq org-hide-emphasis-markers t)

;move to trash
(setq-default delete-by-moving-to-trash t)

;disable the startup screen
;(setq inhibit-startup-screen t)

;setting height and width of startup frame size
(add-to-list 'default-frame-alist '(height . 40))
(add-to-list 'default-frame-alist '(width . 90))

;change below to 0 to hide menu and tool bar
(scroll-bar-mode 0)
(tool-bar-mode 0)
(menu-bar-mode 0)
(fringe-mode 0)
(electric-pair-mode 1)
(repeat-mode 1)
(which-key-mode 1)
(global-so-long-mode 1)
(save-place-mode 1)
(column-number-mode 1)
(size-indication-mode 1)
(minibuffer-depth-indicate-mode 1)
;(global-completion-preview-mode 1)
(context-menu-mode 0)

(setq gc-cons-threshold 100000000)

;; (setq display-line-numbers-type 'visual)
(setq display-line-numbers-type 'relative)
(global-display-line-numbers-mode 1)

;;disable the error sound
(setq visible-bell t)
(setq ring-bell-function 'ignore)

;; Translate C-h to DEL
;(keyboard-translate ?\C-h ?\C-?)
;; Define M-h to help  ---  please don't add an extra ' after help!
;(global-set-key "\M-h" 'help)

;setting single escape key instead of thrice
;(global-set-key (kbd "<escape>")      'keyboard-escape-quit)

; dired
(global-set-key (kbd "C-x C-j") 'dired-jump)

;indeting 4 spaces
(setq-default indent-tabs-mode nil)
(setq-default tab-width 4)

;; Configure C/C++ modes (and others using c-mode-common-hook) for 4-space indent
(add-hook 'c-mode-common-hook
          (lambda ()
            (setq c-basic-offset 4)
            (setq indent-tabs-mode nil))) ; Ensure spaces for CC Mode derived modes

;enabling count for search
(setq isearch-lazy-count t)

; considering whitespace everything between search terms(not for regex search)
; for example "bg green" is going equivalent to "bg.*?green"
(setq search-whitespace-regexp ".*?")

; to type "y" or "n" instead of "yes" or "no"
;(defalias 'yes-or-no-p 'y-or-n-p)
(setq use-short-answers t)

(put 'upcase-region 'disabled nil)

;; delete the region when typing, just like as we expect nowadays.
(delete-selection-mode t)

;; Enable global visual line mode
(global-visual-line-mode t)

;disable backup
(setq make-backup-files nil)
;disable auto save
(setq auto-save-default nil)
;disable lock files
(setq create-lockfiles nil)
;; Keep all backup and auto-save files in one directory
(setq backup-directory-alist '(("." . "~/.emacs.d/backups")))
(setq auto-save-file-name-transforms '((".*" "~/.emacs.d/auto-save-list/" t)))

;(setq ediff-split-window-function 'split-window-horizontally)
;(split-window-horizontally)

(global-hl-line-mode 0)
;(set-face-background 'hl-line "midnight blue")

; Smooth scroll
(setq scroll-step 3)

; Stop Emacs from losing undo information by
; setting very high limits for undo buffers
(setq undo-limit 20000000)
(setq undo-strong-limit 40000000)

;add a cursor to each line
(global-set-key (kbd "C-S-c C-S-c") 'mc/edit-lines)

;add cursor based on keywords(mark the word and add more cursors)
(global-set-key (kbd "C->") 'mc/mark-next-like-this)
(global-set-key (kbd "C-<") 'mc/mark-previous-like-this)
(global-set-key (kbd "C-c C-<") 'mc/mark-all-like-this)

; C-j to insert new line in multiple-cursor mode, and C-g or <return> to quit.

(global-auto-revert-mode 1)
(setq global-auto-revert-non-file-buffers t)
(setq auto-revert-verbose nil)

(add-hook 'html-mode-hook
          (lambda ()
            (setq sgml-basic-offset 4)))

;; goto-chg installed
;(global-set-key (kbd "C-M-,") 'goto-last-change)

(global-set-key (kbd "C-c a") 'rectangle-number-lines)
(global-set-key (kbd "C-c r") 'reverse-region)

;; Function to run async shell commands silently with completion
(defun my-inhibit-async-window (buffer &optional _)
  "Prevent BUFFER from being displayed in a window."
  'inhibit-window)

(defun my-silent-async-shell-command (command)
  "Run COMMAND asynchronously without displaying its buffer.
Supports filename completion for commands."
  (interactive
   (list
    (let ((initial-input ""))
      ;; Use read-shell-command which supports completion
      (read-shell-command "Async Shell command: " initial-input))))

  (let ((display-buffer-alist
         (cons '("\\*Async Shell Command\\*" (my-inhibit-async-window))
               display-buffer-alist)))
    (async-shell-command command)))

(global-set-key (kbd "C-c s") 'my-silent-async-shell-command)

(global-set-key (kbd "C-M-,") 'goto-last-change)

; for disabling title bar
; (add-to-list 'default-frame-alist '(undecorated . t))

(setq dired-create-destination-dirs 'always)
(setq dired-create-destination-dirs-on-trailing-dirsep t)

; to set the suggested shell in tramp mode to bash always
;(setq explicit-shell-file-name "/bin/bash")

;; =======================================================
;; Frame Transparency (Requires a compositor like Picom)
;; =======================================================

;; Set transparency for the initial frame.
;; The value is an integer from 0 (fully transparent) to 100 (fully opaque).
;(set-frame-parameter (selected-frame) 'alpha 90)

;; Make this setting the default for all new frames (windows) as well.
;(add-to-list 'default-frame-alist '(alpha . 90))

;(setq scroll-conservatively 101)

(use-package beacon
    :ensure t
    :config (beacon-mode 1))

(pixel-scroll-precision-mode 1)

;;; ========================================
;;; HI-LOCK (Built-in Highlighting)
;;; ========================================
(global-hi-lock-mode 1)

;; Automatically choose different colors for each new highlight
(setq hi-lock-auto-select-face t)

;; ========================================
;; Keybindings
;; ========================================
;; Unhighlight ALL highlights at once
(defun my/unhighlight-all ()
  "Remove all hi-lock highlights in the current buffer."
  (interactive)
  (unhighlight-regexp t))

;; Change color of existing highlight at point
(defun my/hi-lock-change-face-at-point ()
  "Remove current highlight at point and re-highlight with chosen face."
  (interactive)
  (when-let ((regexp (find-tag-default-as-symbol-regexp)))
    (unhighlight-regexp regexp)
    (let ((current-prefix-arg '(4)))
      (hi-lock-face-symbol-at-point))))

;; Bindings under M-s h (search-map)
(define-key search-map (kbd "hU") #'my/unhighlight-all)  ; M-s h U
(global-set-key (kbd "M-s h c") #'my/hi-lock-change-face-at-point) ; M-s h c

(setq hi-lock-face-defaults
      '("hi-salmon" "show-paren-mismatch" "cua-global-mark" "cua-rectangle"
        "hi-aquamarine" "hi-pink" "info-index-match"))

;;; parenthesis
(setq show-paren-style 'mixed)
(setq show-paren-when-point-inside-paren t)
(setq show-paren-delay 0)

;(add-hook 'prog-mode-hook #'subword-mode)

(global-set-key (kbd "C-c A") #'align-regexp)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; C/C++ code runner for Windows: Microsoft's compiler (cl.exe) from Visual Studio.
;; Same keys and the same build rules as the Linux block. Everything lives here.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;
;;   C-c C-c   build + run under AddressSanitizer   (C-u C-c C-c: ask for program args)
;;   C-c C-b   build only
;;   C-c m c   check: Microsoft's static analyzer (/analyze)
;;   C-c m v   debug CRT + run-time checks (/RTC1 /MDd): stack corruption,
;;             uninitialized locals, heap guard bytes. Failures open a dialog:
;;             Retry stops in the Visual Studio debugger at the bad line.
;;   C-c m u   UB diff: /Od vs /O2 output       C-c m a   assembly with source lines
;;   C-c m e   preprocessed source              C-c m f   Windows SDK and CRT macros
;;   C-c m r   release build + run              C-c m d   dumpbin: PE headers, imports
;;   C-c m g   Visual Studio debugger           C-c m w   WinDbg
;;   C-c m s   run in its own console window (programs that read input)
;;   C-c m C-h list these keys
;;
;; What gets built (no per-project setup), as on Linux:
;;   - The program is the file with main(), wmain(), WinMain() or wWinMain(): this
;;     file if it has one, else the one in this folder or above. If there are
;;     several, the one with WinMain wins (win32_main.c over linux_main.c), then main.c.
;;     A src/, test/, tests/ or examples/ folder belongs to the folder above it.
;;   - If that file #includes a .c file: unity build, that file alone. If it
;;     includes none of your own headers: that file alone (exercise mode). Else every
;;     .c without a main under the project folder is linked in.
;;   - WinMain links as a GUI program (/SUBSYSTEM:WINDOWS), main as a console one.
;;   - Libraries: the usual Windows ones always (an import library only adds DLLs
;;     you actually call), plus any your #includes need (table `my-msvc-libs').
;;   - NAME.rc next to NAME.c (any .rc in project mode) is compiled with rc.exe
;;     and linked in: menus, dialogs, accelerators, icons.
;;
;; The first build in each Emacs session takes a few seconds: it runs Visual
;; Studio's vcvars64.bat once and copies the PATH, INCLUDE and LIB it sets into
;; Emacs, so cl, link, rc, dumpbin and the AddressSanitizer DLL are found.
;;
;; Each key writes .build\NAME.MODE.cmd and runs it: every command is echoed
;; with a "+" in *compilation*, and you can run that .cmd from a Developer Command
;; Prompt to repeat it. *compilation* is interactive (type input, RET), but output
;; reaches it through a pipe, so printf output may only appear when the program
;; exits. For programs that ask for input, use C-c m s. M-g n / M-g p walk
;; compiler messages and AddressSanitizer frames; RET jumps to the line.

(require 'compile)
(require 'subr-x)
(require 'cl-lib)
;; No closures below (apply-partially instead), so lexical-binding doesn't matter.

;;;; ------------------------------------------------------------ 1. flags (edit here)

(defvar my-msvc-vcvars nil
  "Full path of vcvars64.bat. nil: ask vswhere for the newest Visual Studio with C++.")

(defvar my-msvc-common
  '("/nologo" "/utf-8" "/FC" "/diagnostics:column" "/D_CRT_SECURE_NO_WARNINGS")
  "Every compile. /FC: full paths in messages, so they are clickable. /utf-8: source
and strings are UTF-8. _CRT_SECURE_NO_WARNINGS: strcpy, sprintf and friends are
standard C; the *_s replacements warning C4996 pushes are Microsoft-only.")

(defvar my-msvc-warn
  '("/W4"                                     ; /Wall is mostly noise
    "/external:anglebrackets" "/external:W0"  ; <headers> aren't yours: no warnings from them
    "/w14255"                ; f() instead of f(void): no prototype (like -Wstrict-prototypes)
    "/w14668"                ; undefined macro in #if quietly becomes 0 (like -Wundef)
    "/w14242" "/w14254"      ; conversions that can lose data (like -Wconversion)
    "/w14062"                ; a switch on an enum misses a value
    "/w14296")               ; a comparison that is always true or false
  "Warnings. The /w1NNNN ones are off by default; this turns them on at level 1.")

(defvar my-msvc-err
  '("/we4013"                ; call to an undeclared function (C assumes it returns int)
    "/we4047"                ; an int used as a pointer, or the reverse
    "/we4133"                ; incompatible pointer types
    "/we4020" "/we4024"      ; wrong number or types of arguments
    "/we4715")               ; a path falls off the end of a non-void function
  "Warnings that are always a crash become errors. Everything else stays a
warning, so you can still run broken code on purpose and watch it fail.")

(defvar my-msvc-dbg '("/Od" "/Zi" "/fsanitize=address" "/MD")
  "Debug build: no optimisation (every variable visible in a debugger), debug info,
AddressSanitizer. ASan can't be combined with /RTC or incremental linking.")

(defvar my-msvc-rtc '("/Od" "/Zi" "/RTC1" "/MDd")
  "Debug-CRT build. /RTC1 checks each stack frame on return and fills locals with
0xCC (the int3 byte, so stray jumps into stack garbage stop at once). /MDd puts
guard bytes (0xFD) around heap blocks, fills new ones with 0xCD and freed ones with 0xDD.")

(defvar my-msvc-plain '("/Od" "/Zi" "/MD") "Plain build, for the UB diff.")

(defvar my-msvc-rel '("/O2" "/Zi" "/MD" "/GS" "/sdl" "/guard:cf")
  "Release: optimised, stack cookies, extra security checks, Control Flow Guard.")

(defvar my-msvc-link '("/DEBUG" "/INCREMENTAL:NO")
  "Linker flags for every build: a .pdb for debuggers, no incremental linking (ASan).")

(defvar my-msvc-link-rel '("/OPT:REF" "/OPT:ICF" "/guard:cf" "/DYNAMICBASE"
                           "/HIGHENTROPYVA" "/NXCOMPAT" "/CETCOMPAT")
  "Extra linker flags for the release build: the image hardening bits dumpbin shows.")

(defvar my-msvc-cpp '("/std:c++20" "/EHsc" "/permissive-") "Added when the program is C++.")

(defvar my-msvc-extra-cflags nil "Extra cl flags, e.g. '(\"/DUNICODE\" \"/D_UNICODE\").")
(defvar my-msvc-extra-libs nil "Extra libraries, e.g. '(\"ntdll.lib\").")

;;;; ------------------------------------------------------------ 2. libraries

(defvar my-msvc-base-libs
  '("kernel32.lib" "user32.lib" "gdi32.lib" "advapi32.lib" "shell32.lib"
    "ole32.lib" "comdlg32.lib" "winspool.lib")
  "Always linked. The linker only takes the functions you call from an import
library, so a library you never call adds nothing to the program.")

(defvar my-msvc-libs
  '(("winsock2.h" . "ws2_32.lib")   ("ws2tcpip.h" . "ws2_32.lib")
    ("mswsock.h" . "mswsock.lib")   ("iphlpapi.h" . "iphlpapi.lib")
    ("winhttp.h" . "winhttp.lib")   ("wininet.h" . "wininet.lib")
    ("dbghelp.h" . "dbghelp.lib")   ("dbgeng.h" . "dbgeng.lib")
    ("psapi.h" . "psapi.lib")       ("tdh.h" . "tdh.lib")
    ("wevtapi.h" . "wevtapi.lib")   ("commctrl.h" . "comctl32.lib")
    ("mmsystem.h" . "winmm.lib")    ("timeapi.h" . "winmm.lib")
    ("shlwapi.h" . "shlwapi.lib")   ("pathcch.h" . "pathcch.lib")
    ("dwmapi.h" . "dwmapi.lib")     ("uxtheme.h" . "uxtheme.lib")
    ("shellscalingapi.h" . "shcore.lib")
    ("wincrypt.h" . "crypt32.lib")  ("bcrypt.h" . "bcrypt.lib")
    ("ncrypt.h" . "ncrypt.lib")     ("userenv.h" . "userenv.lib")
    ("wtsapi32.h" . "wtsapi32.lib") ("lm.h" . "netapi32.lib")
    ("powrprof.h" . "powrprof.lib") ("setupapi.h" . "setupapi.lib")
    ("winver.h" . "version.lib")    ("oleauto.h" . "oleaut32.lib")
    ("d2d1.h" . "d2d1.lib")         ("dwrite.h" . "dwrite.lib")
    ("d3d11.h" . "d3d11.lib")       ("dxgi.h" . "dxgi.lib"))
  "Header (lower case) -> import library. ntdll.lib is left out on purpose: it
also exports memcpy, strlen and others, which would then bind to ntdll instead of
the C runtime. For Nt* calls use GetProcAddress, or #pragma comment(lib, \"ntdll.lib\").
Any #pragma comment(lib, ...) in your source works too.")

;;;; ------------------------------------------------------------ 3. what to build

(defvar-local my-msvc-args ""
  "Program arguments for this buffer, as cmd text (so \"< in.txt\" works).")

(defvar my-msvc--env-ready nil "Non-nil once the Visual Studio environment is loaded.")

(defun my-msvc--win (path)
  "PATH with backslashes, as cmd and cl expect."
  (subst-char-in-string ?/ ?\\ path))

(defun my-msvc--vswhere (&rest args)
  "Run vswhere.exe with ARGS for the newest Visual Studio with C++; first line or nil."
  (let ((vswhere (expand-file-name "Microsoft Visual Studio/Installer/vswhere.exe"
                                   (or (getenv "ProgramFiles(x86)") "C:/Program Files (x86)"))))
    (when (file-exists-p vswhere)
      (let ((out (string-trim
                  (with-output-to-string
                    (apply #'call-process vswhere nil standard-output nil
                           "-latest" "-products" "*"
                           "-requires" "Microsoft.VisualStudio.Component.VC.Tools.x86.x64"
                           args)))))
        (unless (string-empty-p out) (car (split-string out "\n")))))))

(defun my-msvc--vcvars ()
  (or my-msvc-vcvars
      (let* ((dir (my-msvc--vswhere "-property" "installationPath"))
             (bat (and dir (expand-file-name "VC/Auxiliary/Build/vcvars64.bat" dir))))
        (if (and bat (file-exists-p bat))
            bat
          (user-error "No Visual Studio with C++ found: add the \"Desktop development with C++\" workload, or set my-msvc-vcvars")))))

(defun my-msvc--import-env ()
  "Run vcvars64.bat once and copy the environment it sets into Emacs."
  (unless my-msvc--env-ready
    (message "Loading the Visual Studio environment (once per session)...")
    (let* ((tmp (make-temp-file "msvc-env" nil ".cmd"))
           (out (unwind-protect
                    (progn
                      (let ((coding-system-for-write 'utf-8-dos))
                        (write-region (format "@chcp 65001 >nul\n@call \"%s\" >nul\n@set\n"
                                              (my-msvc--win (my-msvc--vcvars)))
                                      nil tmp nil 'silent))
                      (with-temp-buffer
                        (let ((coding-system-for-read 'utf-8-dos))
                          (call-process "cmd.exe" nil t nil "/d" "/c" (my-msvc--win tmp)))
                        (buffer-string)))
                  (delete-file tmp))))
      (dolist (line (split-string out "\n" t))
        (when (string-match "\\`\\([^=\n]+\\)=\\(.*\\)\\'" line)
          (setenv (match-string 1 line) (match-string 2 line))))
      (setq exec-path (append (parse-colon-path (getenv "PATH")) (list exec-directory)))
      (unless (executable-find "cl")
        (user-error "vcvars64.bat ran, but cl.exe is still not on PATH: check my-msvc-vcvars"))
      (setq my-msvc--env-ready t)
      (message "Loading the Visual Studio environment...done"))))

(defconst my-msvc--main-re
  "^\\(?:[A-Za-z_][A-Za-z0-9_]*[ \t]+\\)*\\(w?WinMain\\|w?main\\)[ \t]*("
  "A line that defines main, wmain, WinMain or wWinMain.")

(defun my-msvc--main-kind (file)
  "gui if FILE defines WinMain or wWinMain, console if main or wmain, else nil."
  (with-temp-buffer
    (insert-file-contents file)
    (goto-char (point-min))
    (let ((case-fold-search nil))
      (when (re-search-forward my-msvc--main-re nil t)
        (if (string-match-p "WinMain" (match-string 1)) 'gui 'console)))))

(defconst my-msvc--src-re "\\.\\(?:c\\|cpp\\|cc\\|cxx\\)\\'")

(defun my-msvc--mains-in (dir)
  "The C and C++ files in DIR and DIR/src that define a main."
  (let ((src (expand-file-name "src" dir)))
    (seq-filter #'my-msvc--main-kind
                (append (directory-files dir t my-msvc--src-re)
                        (and (file-directory-p src) (directory-files src t my-msvc--src-re))))))

(defun my-msvc--pick (mains dir)
  "One program out of MAINS: the only one, else the only GUI one, else main.c."
  (let ((gui (seq-filter (lambda (f) (eq (my-msvc--main-kind f) 'gui)) mains))
        (main-c (seq-find (lambda (f) (member (file-name-nondirectory f) '("main.c" "main.cpp"))) mains)))
    (cond ((= (length mains) 1) (car mains))
          ((= (length gui) 1) (car gui))
          (main-c main-c)
          (mains (user-error "Several programs in %s: open the one to run" dir)))))

(defun my-msvc--root ()
  "The file whose main is the program for this buffer."
  (let ((file buffer-file-name))
    (if (and (string-match-p my-msvc--src-re file) (my-msvc--main-kind file))
        file
      ;; No main here (a header, a module): walk up to the folder that holds the
      ;; program, stopping at the repository root (.git) or your home folder.
      (let* ((dir (file-name-directory file))
             (stop (or (locate-dominating-file dir ".git") (expand-file-name "~/")))
             (found nil))
        (while (and dir (not found))
          (setq found (my-msvc--pick (my-msvc--mains-in dir) dir))
          (let ((up (file-name-directory (directory-file-name dir))))
            (setq dir (unless (or found (file-equal-p dir stop) (equal up dir)) up))))
        (or found (user-error "No main or WinMain in this folder or above: open the file that has it"))))))

(defun my-msvc--project-dir (root)
  "ROOT's folder, or the one above it when ROOT is in src/, tests/ and the like."
  (let ((dir (file-name-directory root)))
    (if (member (file-name-nondirectory (directory-file-name dir)) '("src" "test" "tests" "examples"))
        (file-name-directory (directory-file-name dir))
      dir)))

(defun my-msvc--scan (files incdirs)
  "Read FILES and the headers/.c files of yours they include, recursively.
Return (SYSTEM-INCLUDES INCLUDED-C OWN-HEADERS INCDIRS-USED)."
  (let ((queue (copy-sequence files)) seen sys unity own used)
    (while queue
      (let ((f (pop queue)))
        (unless (member f seen)
          (push f seen)
          (with-temp-buffer
            (insert-file-contents f)
            (goto-char (point-min))
            (while (re-search-forward "^[ \t]*#[ \t]*include[ \t]*\\([<\"]\\)\\([^>\"\n]+\\)[>\"]" nil t)
              (let ((kind (match-string 1)) (name (match-string 2)))
                (if (equal kind "<")
                    (cl-pushnew (downcase name) sys :test #'equal)
                  (let* ((here (expand-file-name name (file-name-directory f)))
                         (idir (unless (file-exists-p here)
                                 (seq-find (lambda (d) (file-exists-p (expand-file-name name d))) incdirs)))
                         (path (if idir (expand-file-name name idir) here)))
                    (when idir (cl-pushnew idir used :test #'equal))
                    (when (file-exists-p path)
                      (if (string-match-p my-msvc--src-re path) (push path unity) (push path own))
                      (push path queue))))))))))
    (list sys unity own used)))

(defun my-msvc--plan ()
  "Work out the program for this buffer: a plist with :dir :name :srcs and flags."
  (unless buffer-file-name (user-error "Visit a file first"))
  (when (buffer-modified-p) (save-buffer))   ; scan what you see, not the last save
  (let* ((root (my-msvc--root))
         (dir (my-msvc--project-dir root))
         (incdirs (let ((i (expand-file-name "include" dir))) (and (file-directory-p i) (list i))))
         (first (my-msvc--scan (list root) incdirs))
         (project (not (or (nth 1 first) (null (nth 2 first)))))
         (no-dot (lambda (d) (not (string-prefix-p "." (file-name-nondirectory d)))))
         (srcs (if project
                   (cons root (seq-remove #'my-msvc--main-kind
                                          (directory-files-recursively dir my-msvc--src-re nil no-dot)))
                 (list root)))     ; unity build, or a file using none of your headers
         (scan (if (cdr srcs) (my-msvc--scan srcs incdirs) first))
         (rcs (if project
                  (directory-files-recursively dir "\\.rc\\'" nil no-dot)
                (let ((rc (concat (file-name-sans-extension root) ".rc")))
                  (and (file-exists-p rc) (list rc)))))
         (libs nil))
    (dolist (h (reverse (nth 0 scan)))
      (let ((e (assoc h my-msvc-libs)))
        (when (and e (not (member (cdr e) my-msvc-base-libs)))
          (cl-pushnew (cdr e) libs :test #'equal))))
    (list :dir dir
          :name (file-name-base root)
          :root (file-relative-name root dir)
          :cpp (not (string-suffix-p ".c" root))
          :gui (eq (my-msvc--main-kind root) 'gui)
          :srcs (mapcar (lambda (s) (file-relative-name s dir)) srcs)
          :rcs (mapcar (lambda (s) (file-relative-name s dir)) rcs)
          :cflags (append (mapcar (lambda (d) (concat "/I" (my-msvc--q (file-relative-name d dir))))
                                  (nth 3 scan))
                          my-msvc-extra-cflags)
          :libs (append my-msvc-base-libs (nreverse libs) my-msvc-extra-libs))))

;;;; ------------------------------------------------------------ 4. the .cmd script

(defun my-msvc--q (path)
  "PATH in double quotes, with backslashes, % doubled (cmd would expand it)."
  (concat "\"" (replace-regexp-in-string "%" "%%" (my-msvc--win path) t t) "\""))

(defun my-msvc--qdir (dir)
  "DIR as a folder argument for /Fo and /Fd: \"dir\\\\\". The doubled backslash
matters: a lone one before the closing quote would escape the quote."
  (concat "\"" (replace-regexp-in-string "%" "%%" (my-msvc--win dir) t t) "\\\\\""))

(defun my-msvc--echo (text)
  "TEXT made safe for a cmd echo line."
  (replace-regexp-in-string "[&|<>^]" "^\\&" (replace-regexp-in-string "%" "%%" text t t)))

(defun my-msvc--line (words &optional tail)
  "Join WORDS into one cmd command, continued with ^ at about 90 columns."
  (let ((out "") (col 0))
    (dolist (w words)
      (when (and (> col 0) (> (+ col 1 (length w)) 90))
        (setq out (concat out " ^\n   ") col 3))
      (setq out (concat out (if (= col 0) "" " ") w)
            col (+ col (if (= col 0) 0 1) (length w))))
    (concat out (or tail ""))))

(defun my-msvc--mkdir (dir)
  (format "@if not exist %s mkdir %s" (my-msvc--q (concat dir "\\")) (my-msvc--q dir)))

(defun my-msvc--cl (plan flags out &optional link-extra)
  "Lines that compile PLAN's sources with FLAGS and link .build\\OUT.exe."
  (let* ((n (plist-get plan :name))
         (obj (format ".build\\obj-%s" out))
         (res (mapcar (lambda (rc) (format ".build\\%s.res" (file-name-base rc))) (plist-get plan :rcs))))
    (append
     (list (my-msvc--mkdir obj))
     (cl-mapcar (lambda (rc r)
                  (my-msvc--line (list "rc" "/nologo" "/fo" (my-msvc--q r) (my-msvc--q rc)) " || exit /b 1"))
                (plist-get plan :rcs) res)
     (list (my-msvc--line
            (append '("cl") my-msvc-common my-msvc-warn my-msvc-err
                    (and (plist-get plan :cpp) my-msvc-cpp)
                    flags (plist-get plan :cflags)
                    (mapcar #'my-msvc--q (plist-get plan :srcs))
                    (mapcar #'my-msvc--q res)
                    (list (concat "/Fe" (my-msvc--q (format ".build\\%s.%s.exe" n out)))
                          (concat "/Fo" (my-msvc--qdir obj))     ; objects and the compiler's .pdb
                          (concat "/Fd" (my-msvc--qdir obj))     ; go to a folder per build kind
                          "/link")
                    my-msvc-link link-extra
                    (list (if (plist-get plan :gui) "/SUBSYSTEM:WINDOWS" "/SUBSYSTEM:CONSOLE"))
                    (plist-get plan :libs))
            " || exit /b 1")))))

(defconst my-msvc--status
  '("@set rc=%ERRORLEVEL%"
    "@cmd /c exit %rc%"
    "@echo."
    "@if %rc% LSS 0 (echo [exit %rc% = 0x%=ExitCode%]) else echo [exit %rc%]"
    "@if \"%=ExitCode%\"==\"C0000005\" echo   access violation: read or write through a bad pointer"
    "@if \"%=ExitCode%\"==\"C00000FD\" echo   stack overflow"
    "@if \"%=ExitCode%\"==\"C0000094\" echo   integer division by zero"
    "@if \"%=ExitCode%\"==\"C0000409\" echo   fail-fast: a /GS stack cookie or a CRT check stopped it"
    "@if \"%=ExitCode%\"==\"C0000374\" echo   heap corruption"
    "@if \"%=ExitCode%\"==\"80000003\" echo   breakpoint (int3) with no debugger attached"
    "@if \"%=ExitCode%\"==\"C000001D\" echo   illegal instruction"
    "@if \"%=ExitCode%\"==\"C0000135\" echo   a DLL was not found: run it from Emacs or a Developer Command Prompt"
    "@exit /b %rc%")
  "Decode the exit code: Windows reports a crash as an NTSTATUS such as 0xC0000005.")

(defun my-msvc--banner (what)
  "A blank line, then a divider naming WHAT, so program output starts clearly."
  (list "@echo." (concat "@echo ---------- " (my-msvc--echo what) " ----------")))

(defun my-msvc--exe (plan out) (format ".build\\%s.%s.exe" (plist-get plan :name) out))

(defun my-msvc--run (plan out)
  "Lines that run .build\\NAME.OUT.exe with this buffer's args, then decode its exit."
  (let* ((exe (my-msvc--exe plan out))
         (args (if (string-empty-p my-msvc-args) "" (concat " " my-msvc-args))))
    (append (my-msvc--banner (concat exe args))
            (list (concat (my-msvc--q exe) args))
            my-msvc--status)))

(defconst my-msvc--macro-labels
  '(("msc_ver" "_MSC_VER" "compiler version: 1950 and up is Visual Studio 2026's")
    ("stdc" "__STDC__" "left as __STDC__: cl's default C is not strict ISO C")
    ("stdc_version" "__STDC_VERSION__" "left as is: no /std:c11 or later given")
    ("win32_winnt" "_WIN32_WINNT" "the Windows version you target: newer APIs stay hidden")
    ("ntddi_version" "NTDDI_VERSION" "the same, down to the update")
    ("unicode" "UNICODE" "empty or 1 = MessageBox means MessageBoxW; left as UNICODE = MessageBoxA")
    ("win64" "_WIN64" "1 = a 64-bit build: pointers 8 bytes, long still 4")
    ("debug_crt" "_DEBUG" "1 = debug C runtime (/MDd)")
    ("crt_dll" "_DLL" "1 = C runtime in a DLL (/MD, /MDd)")
    ("asan" "__SANITIZE_ADDRESS__" "1 = AddressSanitizer is on"))
  "(LABEL MACRO NOTE) shown by C-c m f. Labels are lower case so they never expand.")

(defun my-msvc--macros-source (plan)
  "A tiny C file: your Windows #defines from the program file, windows.h, one line per macro."
  (let ((defs (with-temp-buffer
                (insert-file-contents (expand-file-name (plist-get plan :root) (plist-get plan :dir)))
                (let (out (case-fold-search nil))
                  (goto-char (point-min))
                  (while (re-search-forward
                          "^[ \t]*#[ \t]*define[ \t]+\\(?:UNICODE\\|_UNICODE\\|_WIN32_WINNT\\|WINVER\\|NTDDI_VERSION\\|WIN32_LEAN_AND_MEAN\\|NOMINMAX\\|STRICT\\)\\_>.*$"
                          nil t)
                    (push (match-string 0) out))
                  (nreverse out)))))
    (concat (string-join defs "\n") (if defs "\n" "")
            "#include <windows.h>\n"
            (mapconcat (lambda (m) (format "@@ %-14s = %s" (nth 0 m) (nth 1 m))) my-msvc--macro-labels "\n")
            "\n")))

(defun my-msvc--script (mode plan)
  "The cmd script for MODE, as a list of lines."
  (let* ((n (plist-get plan :name))
         (b (concat ".build\\" n))
         (root (my-msvc--q (plist-get plan :root)))
         (args (if (string-empty-p my-msvc-args) "" (concat " " my-msvc-args)))
         (head (list "@chcp 65001 >nul" "@prompt +$S"))   ; echo every command as "+ cmd"
         (body
          (pcase mode
            ("build" (cons "rem debug build: /Od for debuggers, AddressSanitizer on"
                           (my-msvc--cl plan my-msvc-dbg "dbg")))
            ("run" (append (list "rem debug build, then run under AddressSanitizer")
                           (my-msvc--cl plan my-msvc-dbg "dbg")
                           (my-msvc--run plan "dbg")))
            ("check" (list "rem check: Microsoft's static analyzer, on your files only (not system headers)"
                           (my-msvc--mkdir ".build\\obj-check")
                           (my-msvc--line
                            (append '("cl" "/c" "/O2" "/analyze" "/analyze:external-")
                                    my-msvc-common my-msvc-warn my-msvc-err
                                    (and (plist-get plan :cpp) my-msvc-cpp) (plist-get plan :cflags)
                                    (mapcar #'my-msvc--q (plist-get plan :srcs))
                                    (list (concat "/Fo" (my-msvc--qdir ".build\\obj-check")))))))
            ("rtc" (append (list "rem debug C runtime + run-time checks. A failure opens a dialog:"
                                 "rem Retry stops in the Visual Studio debugger at the bad line.")
                           (my-msvc--cl plan my-msvc-rtc "rtc")
                           (my-msvc--run plan "rtc")))
            ("ub" (append (list "rem same program at /Od and /O2. Correct C cannot change meaning with optimisation."
                                "rem A program that never exits hangs here: C-c C-k stops it.")
                          (my-msvc--cl plan my-msvc-plain "O0")
                          (my-msvc--cl plan (cons "/O2" (cdr my-msvc-plain)) "O2")
                          (list (format "%s%s <nul >%s 2>&1" (my-msvc--q (my-msvc--exe plan "O0")) args (my-msvc--q (concat b ".O0.out")))
                                (format "@echo [exit %%ERRORLEVEL%%]>>%s" (my-msvc--q (concat b ".O0.out")))
                                (format "%s%s <nul >%s 2>&1" (my-msvc--q (my-msvc--exe plan "O2")) args (my-msvc--q (concat b ".O2.out")))
                                (format "@echo [exit %%ERRORLEVEL%%]>>%s" (my-msvc--q (concat b ".O2.out"))))
                          (my-msvc--banner "output at /Od vs /O2")
                          (list (format "fc /n %s %s" (my-msvc--q (concat b ".O0.out")) (my-msvc--q (concat b ".O2.out")))
                                "@if errorlevel 1 goto differ"
                                "@echo == same output: no symptom, which is not proof of no UB"
                                "@exit /b 0"
                                ":differ"
                                "@echo == DIFFERENT: suspect undefined behaviour. C-c C-c (AddressSanitizer) finds many such lines."
                                "@exit /b 1")))
            ("asm" (list "rem /O2 assembly (Intel syntax), your source lines as \"; N :\" comments"
                         (my-msvc--mkdir ".build\\obj-asm")
                         (my-msvc--line
                          (append '("cl" "/c" "/O2" "/FAs") my-msvc-common
                                  (and (plist-get plan :cpp) my-msvc-cpp) (plist-get plan :cflags)
                                  (list (concat "/Fa" (my-msvc--q (concat b ".asm")))
                                        (concat "/Fo" (my-msvc--qdir ".build\\obj-asm"))
                                        root))
                          " || exit /b 1")))
            ("pp" (list "rem what the compiler really sees after headers and macros"
                        (my-msvc--line
                         (append '("cl" "/P" "/EP") my-msvc-common
                                 (and (plist-get plan :cpp) my-msvc-cpp) (plist-get plan :cflags)
                                 (list (concat "/Fi" (my-msvc--q (concat b ".i"))) root))
                         " || exit /b 1")))
            ("macros" (append
                       (list "rem the macros that decide which Windows API and C runtime you get"
                             (my-msvc--line
                              (append '("cl" "/EP") my-msvc-common (remove "/Zi" my-msvc-dbg)
                                      (plist-get plan :cflags)
                                      (list (my-msvc--q ".build\\macros.c")))
                              " | findstr /b /c:\"@@\"")
                             "@echo.")
                       (mapcar (lambda (m) (format "@echo %-14s %s" (nth 0 m) (my-msvc--echo (nth 2 m))))
                               my-msvc--macro-labels)))
            ("rel" (append (list "rem release build: optimised and hardened, then run")
                           (my-msvc--cl plan my-msvc-rel "rel" my-msvc-link-rel)
                           (my-msvc--run plan "rel")))
            ("dumpbin" (append (list "rem PE headers (image base, entry point, subsystem, ASLR/NX/CFG bits)"
                                     "rem and every DLL and function the program imports")
                               (my-msvc--cl plan my-msvc-dbg "dbg")
                               (my-msvc--banner (my-msvc--exe plan "dbg"))
                               (list (format "dumpbin /nologo /headers /imports %s"
                                             (my-msvc--q (my-msvc--exe plan "dbg"))))))
            ("console" (append (list "rem debug build, then run in a console window of its own")
                               (my-msvc--cl plan my-msvc-dbg "dbg")
                               (list (format "start \"%s\" %s" n (my-msvc--q (concat b ".console.cmd"))))))
            (_ (error "Unknown mode %s" mode)))))
    (append head body)))

(defun my-msvc--console-script (plan)
  "The .cmd that `start' opens in a new console window."
  (let ((args (if (string-empty-p my-msvc-args) "" (concat " " my-msvc-args))))
    (list "@echo off"
          (concat (my-msvc--q (my-msvc--exe plan "dbg")) args)
          "echo."
          "echo [exit %ERRORLEVEL%]"
          "pause")))

;;;; ------------------------------------------------------------ 5. running it

(defvar my-msvc-error-regexps '(msft my-msvc-asan)
  "Report formats recognised in *compilation*: cl messages (Emacs's msft rule) and
AddressSanitizer frames in your own files. Nothing else, so your program's output
isn't mistaken for errors.")

(setq compilation-max-output-line-length nil)   ; show whole lines: the flags are the point

(defun my-msvc--write (dir name lines)
  "Write LINES to DIR/.build/NAME with CRLF line ends (labels in LF-only .cmd files misbehave)."
  (let ((coding-system-for-write 'utf-8-dos))
    (make-directory (expand-file-name ".build" dir) t)
    (write-region (concat (string-join lines "\n") "\n") nil
                  (expand-file-name (concat ".build/" name) dir) nil 'silent)))

(defun my-msvc--start (dir script &optional on-success)
  "Run .build\\SCRIPT in DIR, in an interactive *compilation* buffer.
ON-SUCCESS runs once, only if the script exits 0."
  (let* ((default-directory dir)
         (coding-system-for-read 'utf-8-dos)
         (compilation-scroll-output t)
         (buf (compile (concat ".build\\" script) t)))   ; t = comint: stdin works
    (with-current-buffer buf
      (setq-local compilation-error-regexp-alist my-msvc-error-regexps)
      (when on-success
        ;; Buffer-local and one-shot: the next compile resets the buffer.
        (add-hook 'compilation-finish-functions
                  (apply-partially #'my-msvc--on-finish on-success) nil t)))
    buf))

(defun my-msvc--on-finish (fn _buf status)
  "Call FN if the script exited 0."
  (when (string-prefix-p "finished" status) (funcall fn)))

(defun my-msvc--do (mode &optional ask on-success)
  "Build and run MODE for this buffer. With ASK, read program args first."
  (when ask (setq my-msvc-args (read-string "Program args: " my-msvc-args)))
  (my-msvc--import-env)
  (let* ((plan (my-msvc--plan))
         (dir (plist-get plan :dir))
         (script (format "%s.%s.cmd" (plist-get plan :name) mode)))
    (when (equal mode "macros") (my-msvc--write dir "macros.c" (list (my-msvc--macros-source plan))))
    (when (equal mode "console")
      (my-msvc--write dir (concat (plist-get plan :name) ".console.cmd") (my-msvc--console-script plan)))
    (my-msvc--write dir script (my-msvc--script mode plan))
    (my-msvc--start dir script on-success)))

(defun my-msvc--asm-file ()
  "The source file for an \"; N :\" line in a /FAs listing: the last \"; File\" above it."
  (save-match-data
    (save-excursion
      (when (re-search-backward "^; File \\(.+\\)$" nil t)
        (string-trim-right (match-string-no-properties 1))))))

(defun my-msvc--asan-file ()
  "The file of an AddressSanitizer frame, only if it exists here (not the CRT's build paths)."
  (let ((f (match-string-no-properties 1)))
    (and (file-exists-p f) f)))

(defun my-msvc--show-file (file mode-fn &optional asm)
  "Display FILE freshly read, in MODE-FN, read-only.
With ASM, make \"; N :\" source lines jump to the source."
  (let ((buf (find-file-noselect file t)))
    (with-current-buffer buf
      (let ((inhibit-read-only t)) (revert-buffer t t t))
      (funcall mode-fn)
      (when asm
        (setq-local compilation-error-regexp-alist '(my-msvc-asm))
        (setq-local compilation-skip-threshold 0)   ; M-g n visits these "info" lines
        (compilation-minor-mode 1))
      (read-only-mode 1))
    (display-buffer buf '((display-buffer-reuse-window display-buffer-use-some-window)))))

(defun my-msvc--output (suffix)
  "Absolute path of this buffer's program output with SUFFIX, e.g. \".dbg.exe\"."
  (let ((plan (my-msvc--plan)))
    (expand-file-name (concat ".build/" (plist-get plan :name) suffix) (plist-get plan :dir))))

;;;; ------------------------------------------------------------ 6. commands and keys

(defun my-msvc-run (&optional ask)
  "Debug build, then run under AddressSanitizer. With C-u, ask for program args."
  (interactive "P") (my-msvc--do "run" ask))
(defun my-msvc-build () "Debug build only." (interactive) (my-msvc--do "build"))
(defun my-msvc-check () "Microsoft's static analyzer." (interactive) (my-msvc--do "check"))
(defun my-msvc-macros () "Windows SDK and C runtime macros." (interactive) (my-msvc--do "macros"))
(defun my-msvc-dumpbin () "PE headers and imports of the debug build." (interactive) (my-msvc--do "dumpbin"))
(defun my-msvc-rtc (&optional ask) "Debug CRT + /RTC1 build, then run." (interactive "P") (my-msvc--do "rtc" ask))
(defun my-msvc-ub-diff (&optional ask) "Diff /Od and /O2 output." (interactive "P") (my-msvc--do "ub" ask))
(defun my-msvc-release (&optional ask) "Hardened /O2 build, then run." (interactive "P") (my-msvc--do "rel" ask))
(defun my-msvc-console (&optional ask) "Debug build, run in its own console." (interactive "P") (my-msvc--do "console" ask))

(defun my-msvc-asm ()
  "/O2 assembly; RET on a \"; N :\" line jumps to that source line."
  (interactive)
  (my-msvc--import-env)
  (my-msvc--do "asm" nil (apply-partially #'my-msvc--show-file (my-msvc--output ".asm") #'asm-mode t)))

(defun my-msvc-preprocess ()
  "Show the preprocessed translation unit."
  (interactive)
  (my-msvc--import-env)
  (my-msvc--do "pp" nil (apply-partially #'my-msvc--show-file (my-msvc--output ".i") #'c-mode)))

(defun my-msvc--launch (program before exe args)
  "Start PROGRAM with the arguments BEFORE, then EXE and ARGS (cmd text), outside Emacs."
  (apply #'start-process (file-name-base program) nil program
         (append before (list exe) (split-string-and-unquote args))))

(defun my-msvc-vs-debugger (&optional ask)
  "Debug build, then open it in the Visual Studio debugger: F11 steps into main,
F5 runs; an AddressSanitizer report stops the debugger at the bad line."
  (interactive "P")
  (when ask (setq my-msvc-args (read-string "Program args: " my-msvc-args)))
  (my-msvc--import-env)
  (let ((devenv (or (executable-find "devenv")
                    (my-msvc--vswhere "-property" "productPath")
                    (user-error "devenv.exe not found"))))
    (my-msvc--do "build" nil
                 (apply-partially #'my-msvc--launch devenv '("/DebugExe")
                                  (my-msvc--win (my-msvc--output ".dbg.exe")) my-msvc-args))))

(defun my-msvc-windbg (&optional ask)
  "Debug build, then open it in WinDbg (it stops before main: g runs).
With AddressSanitizer, type sxd av first: ASan's own memory faults are expected."
  (interactive "P")
  (when ask (setq my-msvc-args (read-string "Program args: " my-msvc-args)))
  (my-msvc--import-env)
  (let ((windbg (or (executable-find "WinDbgX")
                    (user-error "WinDbg not found: winget install Microsoft.WinDbg"))))
    (my-msvc--do "build" nil
                 (apply-partially #'my-msvc--launch windbg nil
                                  (my-msvc--win (my-msvc--output ".dbg.exe")) my-msvc-args))))

(defvar my-msvc-map
  (let ((m (make-sparse-keymap)))
    (define-key m "c" #'my-msvc-check)
    (define-key m "v" #'my-msvc-rtc)
    (define-key m "u" #'my-msvc-ub-diff)
    (define-key m "a" #'my-msvc-asm)
    (define-key m "e" #'my-msvc-preprocess)
    (define-key m "f" #'my-msvc-macros)
    (define-key m "r" #'my-msvc-release)
    (define-key m "d" #'my-msvc-dumpbin)
    (define-key m "g" #'my-msvc-vs-debugger)
    (define-key m "w" #'my-msvc-windbg)
    (define-key m "s" #'my-msvc-console)
    m)
  "Inspection tools, under C-c m.")

(defun my-c-cpp-mode-hook-setup ()
  "Keys for C and C++ buffers."
  (local-set-key (kbd "C-c C-c") #'my-msvc-run)    ;; build + run
  (local-set-key (kbd "C-c C-b") #'my-msvc-build)  ;; build only
  (local-set-key (kbd "C-c m") my-msvc-map))       ;; the inspection tools

(dolist (hook '(c-ts-mode-hook c++-ts-mode-hook c-mode-hook c++-mode-hook))
  (add-hook hook #'my-c-cpp-mode-hook-setup))

;;;; ------------------------------------------------------------ 7. clickable reports

(with-eval-after-load 'compile
  ;; AddressSanitizer frame: "    #0 0x7ff6a1b2 in main C:\work\hello.c:7". Frames
  ;; inside the C runtime point at Microsoft's build machine and are skipped.
  (add-to-list 'compilation-error-regexp-alist-alist
               '(my-msvc-asan
                 "^ +#[0-9]+ 0x[0-9a-f]+ in [^ \n]+ \\([A-Za-z]:[^:\n]+\\):\\([0-9]+\\)\\(?::\\([0-9]+\\)\\)?$"
                 my-msvc--asan-file 2 3 1))
  ;; /FAs listing: "; 12   :     return a + b;". Used only in .asm buffers.
  (add-to-list 'compilation-error-regexp-alist-alist
               '(my-msvc-asm "^; +\\([0-9]+\\)[ \t]+:" my-msvc--asm-file 1 nil 0)))

;;;; ------------------------------------------------------------ 8. window placement
;; *compilation* opens on the right and is selected, so you can type into your program.

(defun my-custom-display-compilation-on-right (buffer _alist)
  "Display BUFFER in a window to the right, creating one if necessary."
  (let ((target-window (if (one-window-p t)
                           (split-window-right)
                         (next-window (selected-window) nil t))))
    (select-window target-window)
    (set-window-buffer target-window buffer)
    target-window))

(add-to-list 'display-buffer-alist
             '("\\*compilation\\*" (my-custom-display-compilation-on-right)))

(message "MSVC runner loaded.")
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; C/C++ code runner (Windows)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages nil))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
