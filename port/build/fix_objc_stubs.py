import re, sys

path = sys.argv[1]
text = open(path).read()

def repl(m):
    sym = m.group(1)
    _, sel, cls = sym.split("$", 2)
    safe = re.sub(r'[^A-Za-z0-9_]', '_', sym)
    return f'''\t.text
\t.globl "_{sym}"
\t.p2align 2
"_{sym}":
\tsub sp, sp, #80
\tstp x2, x3, [sp, #16]
\tstp x4, x5, [sp, #32]
\tstp x6, x7, [sp, #48]
\tstr x30, [sp, #64]
\tadrp x0, Lsel_{safe}@PAGE
\tadd x0, x0, Lsel_{safe}@PAGEOFF
\tbl _sel_registerName
\tmov x1, x0
\tldr x30, [sp, #64]
\tldp x6, x7, [sp, #48]
\tldp x4, x5, [sp, #32]
\tldp x2, x3, [sp, #16]
\tadd sp, sp, #80
\tadrp x0, {cls}@GOTPAGE
\tldr x0, [x0, {cls}@GOTPAGEOFF]
\tb _objc_msgSend
\t.section\t__TEXT,__cstring,cstring_literals
Lsel_{safe}:
\t.asciz\t"{sel}"'''

pattern = re.compile(
    r'\t\.text\n\t\.globl "_(objc_msgSendClass\$[^"]+)"\n\t\.p2align 2\n"_[^"]+":.*?\n\t\.asciz\t"[^"]+"',
    re.DOTALL
)
new_text, count = pattern.subn(repl, text)
open(path, "w").write(new_text)
print(f"Replaced {count} objc_msgSendClass stubs with real objc_msgSend trampolines")
