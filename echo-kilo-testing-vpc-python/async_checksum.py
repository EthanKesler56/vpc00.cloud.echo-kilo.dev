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
import asyncio



load_dotenv()


"""
async def greet():
    print("Hello!")

    await asyncio.sleep(2)
    print("Welcome to Python!")

asyncio.run(greet())

"""

test_tank = os.getenv('TEST_TANK')

async def test():
 rootDir = test_tank
 test_dict = {}
 files = {}
 test_list = []
 #for dirName, subdirList, fileList in os.walk(rootDir):
 for item in Path(rootDir).glob('*'):
  for dirName,subdirList,fileList in os.walk(item):
   print("HERE",dirName,subdirList,fileList)

    
asyncio.run(test())
        
