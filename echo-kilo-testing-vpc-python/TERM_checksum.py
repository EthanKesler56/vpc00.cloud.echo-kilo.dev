import os
import hashlib
from pathlib import Path
import boto3
import time
from dotenv import load_dotenv, dotenv_values
import json
import pprint

load_dotenv()
"""
Need a way to determine the local directories, and then pass that into cloud_script so that it creates the corresponding s3 buckets.



"""
tank = os.getenv("Tank")


#Get the local checksum of files
def get_dirs(directory):
 dir_list = []
 """
  os.walk(directory) by itself is a 'generator' class type. 
 'next' method prints the next item from an iterator. Iterator being os.walk(directory) in this case.
  if printed without 'next' -> I get <generator object walk at 0xMEMADDRESS>, 
  but with next I get a tuple containing the info about the passed directory parameter.  
 """
 
 """
 Getting the top level dirs of the passed directory param, while ignoring any hidden dirs. 
 dirs is a list, not a tuple*, the list of top level dirs is a list but an element in the returned tuple. 
 """
 

 dirs = next(os.walk(directory))[1]
 for dir in dirs:
  if not dir.startswith('.'):   
   
   dir_list.append(dir)
   
 return dir_list ## -> This is what should be passed to cloud env python script! 



"""
Need a function to run checksum on every file from every directory in the 'dir_list' parameter. 
I want the key of the top level dict to show the top level folder. 
I hate this function so much.
"""
def checksum(directory_list):
  path = os.getenv('TANK')
  new_dict = {}
  sub_dir = {}
  output = get_dirs(path)
 
  for item in output:
    if os.path.isfile(item):
        full_path = os.path.join(path,item)
        sub_dirs = next(os.walk(full_path))[1]
  
        new_dict[item] =  {
        sub_dir: {}
        for sub_dir in sub_dirs
        }
        for test in (sub_dirs):
            file_path = Path(full_path) / test
            for file in file_path.glob('*'):
                if os.path.isfile(file):
        # with open(str(file), 'rb') as f: 
         #     chk_sum = hashlib.sha256(f.read()).hexdigest()
          
                 new_dict[item][test][file.name] = {"Checksum":"chk_sum"}
  return new_dict
      






        #for nested_file in file.glob('*'): 
          # if os.path.isfile(nested_file): 
         #for file in file_path.glob('*'):
          
           #   with open(str(nested_file), 'rb') as f: 
            #     chk_sum = hashlib.sha256(f.read()).hexdigest()
             #    new_dict[item][test][str(nested_file)] = {"Checksum":chk_sum}
           #if os.path.isdir(nested_file):
            # print(nested_file)
     
  
  
    
       
       

    
    


  
  #Get path
 
  ###Create a list/dict to hold all of the files and their respective checksum for each directory.
  #dic={ name.capitalize():{ key:[] for key in keys} for name in names}
  ### Outer directory should be the name of each top level folder (i.e. 'Personal', and the inner directories are the names of each folder as a key.
  # The values are inner directories with key being each file name and each checksum as the value.)




"""





     #/Volumes/Tank/Individual_Folders
     for file in Path(full_path).glob('**'):
       
       test_dict[path] = sub_dict
       
              ####Need to be able to loop through dirs. 
       if os.path.isfile(file):
        with open(str(file), 'rb') as f: 
            chk_sum = hashlib.sha256(f.read()).hexdigest()
            sub_dict[str(file)] = chk_sum
        with open(desktop + "/results.txt", 'a') as w:
            json.dump(test_dict,w,indent=4)
        
  """
    
       
       

   
     
       
print(checksum(tank))



  

  

   
  
  


     
  
   
 
    



 







files = Path(os.getenv('TANK'))


output = get_dirs(files)
checksum(output)