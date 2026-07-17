import urllib.request
import json
import zipfile
import os
import sys

def main():
    print("Fetching release info...")
    url = "https://storage.googleapis.com/flutter_infra_release/releases/releases_windows.json"
    req = urllib.request.Request(url)
    with urllib.request.urlopen(req) as response:
        data = json.loads(response.read().decode('utf-8'))
    
    current_release = data['current_release']['stable']
    release = next(r for r in data['releases'] if r['hash'] == current_release)
    archive_url = data['base_url'] + "/" + release['archive']
    
    print(f"Downloading {archive_url}...")
    install_dir = r"C:\src"
    if not os.path.exists(install_dir):
        os.makedirs(install_dir)
        
    zip_path = os.path.join(install_dir, "flutter.zip")
    
    urllib.request.urlretrieve(archive_url, zip_path)
    
    print("Extracting...")
    with zipfile.ZipFile(zip_path, 'r') as zip_ref:
        zip_ref.extractall(install_dir)
        
    print("Cleaning up...")
    os.remove(zip_path)
    
    print("Flutter installed at C:\\src\\flutter")

if __name__ == "__main__":
    main()
