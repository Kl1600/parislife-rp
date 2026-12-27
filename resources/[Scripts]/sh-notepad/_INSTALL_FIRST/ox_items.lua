['notepad'] = {
    label = 'Notepad',
    weight = 10,
    stack = false,
    close = true,
    description = 'A notebook that you can write notes in and give the pages to someone else',
    client = {
        image = 'notepad.png',
    },
    server = {
        export = 'sh-notepad.notepadUsed',
    },
},

['notepadpage'] = {
    label = 'Notepad Page',
    weight = 10,
    stack = false,
    close = true,
    description = 'A page torn from someone\'s notebook',
    client = {
        image = 'notepadpage.png',
    },
    server = {
        export = 'sh-notepad.pageUsed',
    },
},