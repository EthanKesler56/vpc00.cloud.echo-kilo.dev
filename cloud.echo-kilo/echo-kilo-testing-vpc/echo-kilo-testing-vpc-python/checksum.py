import os
import hashlib
from pathlib import Path
import boto3
import time
from dotenv import load_dotenv, dotenv_values
import json
import pprint
import tqdm
from concurrent.futures import ThreadPoolExecutor

load_dotenv()





def get_checksum(file_path):
    with open(file_path, "rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()






#Get the local checksum of files
# traverse root directory, and list directories as dirs and files as files


rootDir = os.getenv('DESKTOP')
test_dict = {}
files = {}
test_list = []
for dirName, subdirList, fileList in os.walk(rootDir):

     with ThreadPoolExecutor(max_workers=4) as executor:

        checksums = executor.map(

            get_checksum,

            [os.path.join(dirName, file) for file in fileList]

        )

        test_dict[dirName] = {

            file: checksum

            for file, checksum in tqdm.tqdm(

                zip(fileList, checksums),

                total=len(fileList),

                desc=f"Checksumming {dirName}",

                unit="file"

            )

        }
  
       
     



pprint.pprint(test_dict)
      
  
       
    
      

   
   
      
      
  
   
 

