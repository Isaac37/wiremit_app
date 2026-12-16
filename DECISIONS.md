Component library lives in packages/wm_ui; app and package 

downloaded and added font Poppins-Regular

structure 
ui package lives in packages/wm_ui

app folders grouped by layer

state management and dependencies 
am using provider with change notifier

cold start, loading settings , wallet and identity staus before the first frame makes the hteme not to flicker at launch 

security and privacy 
am using flutter secure storage for preferences and IDs photos are encrypted using cryptography 

backend repositories are mocks with realisitic delays
debugs switches force failure states dashboard error, card not eligible etc 

validation
documents jpg png pdf up 5mb , otp 6 digits 