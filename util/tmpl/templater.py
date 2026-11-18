#! /usr/bin/env python

from sys import argv
from datetime import datetime
from jinja2 import Environment, FileSystemLoader
import argparse
import json


class Templater:
    def __init__(self,args):
        # args are relative paths of project root
        # properties are paths relative to the template environment
        # thus the string manipulation for property init
        self.render = args.render 
        self.data = args.data
        self.workdir = '/'.join(args.template.split('/')[:-1])

        # mod for Latex
        # disruptive enough that Latex ought to have a special templater
        # ref: https://manu.hbrt.eu/latex-generator-using-jinja.html
        self.jinvironment = Environment(
                loader=FileSystemLoader(self.workdir),
                block_start_string='\JINJA{',
                block_end_string='}',
                variable_start_string='\JINJAVAR{',
                variable_end_string='}',
                comment_start_string='\#{',
                comment_end_string='}',
                autoescape=False
        )

        self.template = self.jinvironment.get_template(args.template.split('/')[-1])
        self.content = None

    def return_self(self):
        return vars(self)

    def detect_data_format(self):
        print(f"DEBG: {type(self.data)}")
        try:
            jason = json.loads(self.data)
            self.data = jason
        except Exception as e:
            print(f"WARN: {e}")
        print(f"DEBG: {type(self.data)}")
        return self.data

    def do_render(self):
        self.detect_data_format()
        self.content = self.template.render(data=self.data)
        with open(self.render,mode="w",encoding="utf-8") as f:
            f.write(f"{self.content}\n")
        return self.content

if __name__ == "__main__":
    workdate = datetime.now().strftime("%Y-%m-%d_%H-%M-%S")
    parser = argparse.ArgumentParser(description="Template data")

    parser.add_argument("-r","--render",help="outputfile")
    parser.add_argument("-t","--template",required=True,help="inputtemplate")
    parser.add_argument("-d","--data",required=True,help="datatorender")

    args = parser.parse_args(argv[1:])  
    if str(workdate) == args.render:
        print("WARN: no output destination passed. Using date-time.")

    print(f"INFO: ARGS: {args}")
    templater = Templater(args)
    print(f"INFO: PRPS: {templater.return_self()}")
    templater.do_render()
    print(f"INFO: OUTP: {templater.render}")
    
