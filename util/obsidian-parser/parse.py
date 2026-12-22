#! /usr/bin/env python

import sys
import json
from pathlib import Path
from markdown_to_data import Markdown


class MDReader:
    def __init__(self,fname):
        self.fname = fname
        self.fcontent = self.load_f(self.fname)

    def load_f(self,filepath: str) -> dict:
        text = Path(filepath).read_text()
        md = Markdown(text)
        return md.md_dict

    def find_key(self,dic,key):
        '''Find key at any depth of a pure dict'''
        if key in dic:
            return dic[key]
        for val in dic.values():
            if isinstance(val,dict):
                result = self.find_key(val,key)
                if result is not None:
                    return result
        return None

    def content_present(self,key_name):
        acontent = self.find_key(self.fcontent,key_name)
        if len(acontent) > 1:
            return self.fname
        return None



if __name__ == "__main__":
    argv = sys.argv
    if len(argv) <= 1:
        print("Nothing to do. Exit...")
        sys.exit(1)
    if len(argv) > 1:
        fname = argv[1]
    if len(argv) > 2:
        comm = argv[2]

    md_reader = MDReader(fname)
    art_present = md_reader.content_present("My Art")
    practical_tips = md_reader.content_present("Personal, Professional, Practical")
    if art_present and practical_tips:
        print(" ART:",fname)
        print("TIPS:",fname)
    elif art_present:
        print(" ART:",fname)
    elif practical_tips:
        print("TIPS:",fname)
    else:
        sys.exit(1)


