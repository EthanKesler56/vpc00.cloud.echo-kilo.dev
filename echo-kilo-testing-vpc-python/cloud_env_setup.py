import os
import hashlib
from pathlib import Path
import boto3
import time
import math
import subprocess
from dotenv import load_dotenv, dotenv_values
import json

load_dotenv()

def environment_setup():
    s3 = boto3.client('s3')
    total_bytes = 0
    total_bucket_size = {}
    """
    Ask for user to input the specific names of buckets that they would like to have checksums of files calculated. 
    Append that to a list then pass that list to Terraform to tell it to create instances for each bucket and respective file system as well.

    """
    list_buckets = s3.list_buckets()
    yes_list = []
    for bucket in (list_buckets['Buckets']):
        print(f"Would you like to have {bucket['Name']} added?")
        response = input()
        if response == 'y':
            
            yes_list.append(bucket['Name'])
        elif response == 'n':
            continue 
    """
Loop through all of the buckets that the user selected to have checksums of files calculated, and get the size of each bucket. 
[Explain more here]
    """          
    
    for item in yes_list: 
         
         total_bytes = 0
         paginator = s3.get_paginator("list_objects")
         page_iterator = paginator.paginate(Bucket=item)
        
         for page in page_iterator: 
            for obj in page["Contents"]:
                total_bytes += obj["Size"]
                bucket_size = total_bytes / (1024 ** 3)
         print(f"{item},{bucket_size}")
         total_bucket_size[item] = bucket_size
         
                 
         
     
           
    instance_sizes = {}
    for bucket,size in total_bucket_size.items():
        instance_sizes[bucket] = math.ceil(size * 1.25)



    num_of_instances = len(yes_list)
    tfvars = {
        "instance_sizes":instance_sizes,
        "num_of_instances":num_of_instances
    }
    python_dir = os.getenv("PYTHON_DIR")
    terraform_dir = os.getenv("TERRAFORM_DIR")
    with open(f"{terraform_dir}/terraform.tfvars.json", "w") as file:
        json.dump(tfvars,file,indent=4)

    
    
    subprocess.run([
        "terraform", "apply","-auto-approve"], cwd=terraform_dir)




def run_ssm_doc():
    ec2 = boto3.client('ec2')
    ssm = boto3.client('ssm')
    document = os.getenv('DOCUMENT')
##response is a dictionary 
    response = ec2.describe_instances()
### Reservation is also a dictionary, (i.e. nested dictionary)
    for reservation in response['Reservations']:    
        ##print("HERE", reservation['Instances'])
        for instance in reservation['Instances']: 
            ##instance is the variable that stores the actual 'details' for each EC2 instance. 
            instance_id = instance['InstanceId']
            instance_state = instance['State']
            ##Command holds all of the information that is to be sent to the EC2 instance. Command ID is actually what gets sent to the EC2 instance. 
            #print("INSTANCE: ",instance)
        
            if instance_state['Name'] == 'running':
              ssm_command = ssm.send_command(InstanceIds = [instance_id], DocumentName='terraform-test-document', DocumentVersion='$LATEST')
              command_id = ssm_command['Command']['CommandId']
              time.sleep(2)
              result = ssm.get_command_invocation(CommandId=command_id,InstanceId=instance_id)
              
           
        """
           Next step is to run the checksums on each file, and then find a way to Pythonically return those checksums.
           Process in order: Now just need to run decryption process on both local files and cloud files and then compare them to one another. 
        """






environment_setup()
print("Build Complete! Running SSM Doc now! Please wait patiently")   
time.sleep(30)
run_ssm_doc()    
print("SSM Doc ran!")