# 시험실 폴더의 위치. build.py --lab 이 롬과 도구를 build/lab 에 모아 둔다
import os,sys
LAB=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); PCE=os.path.join(os.path.dirname(LAB),'pce')
sys.path[:0]=[LAB,LAB+'/pce_test']
