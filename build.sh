#! /bin/bash

function build_app() {
    make darwin
    make linux
    #make windows
    #echo "Run Windows build script now"
    #read -p "Press Enter to continue"
    #make windows-sync-back
}

echo "Clean build artifacts"
make clean
echo "Configure and build default app"
./configure_app.sh
echo "Configure and build default app"
build_app
echo "Configure and build BankingApp"
./configure_app.sh "BankingApp" "SecureBank Inc" "3" "2" "BankingCore" "SecureBank Inc" "3" "1"
build_app
echo "Configure and build ECommerceApp"
./configure_app.sh "ECommerceApp" "ShopCorp Ltd" "1" "5" "ECommerceCore" "ShopCorp Ltd" "1" "3"
build_app
echo "Configure and build GameEngine"
./configure_app.sh "GameEngine" "GameStudio Pro" "2" "0" "GameCore" "GameStudio Pro" "2" "0"
build_app
echo "Configure and build MedApp"
./configure_app.sh "MedApp" "HealthTech Solutions" "4" "1" "MedCore" "HealthTech Solutions" "4" "0"
build_app
echo "Configure and build MechanicalBeans"
./configure_app.sh "MechanicalBeans" "Innovate Tech" "1" "3" "MechTools" "Innovate Tech" "1" "5"
build_app
echo "Configure and build JitterBug"
./configure_app.sh "JitterBug" "Jitter Software" "1" "4" "JitterCore" "Jitter Solutions" "1" "4"
build_app
echo "Configure and build KrankyBear Timer"
./configure_app.sh "KrankyBear Timer" "KrankyBear Software" "1" "0" "KrankyBearTools" "KrankyBear Software" "1" "0"
build_app
echo "Configure and build LuckyDuck"
./configure_app.sh "LuckyDuck" "LuckyDuck Software" "1" "2" "LuckyDuckTools" "LuckyDuck Software" "1" "2"
build_app
echo "Configure and build MagicMirror"
./configure_app.sh "MagicMirror" "MagicMirror Software" "1" "1" "MagicMirrorTools" "MagicMirror Software" "1" "1"
build_app
echo "Configure and build NimbleNest"
./configure_app.sh "NimbleNest" "NimbleNest Software" "1" "0" "NimbleNestTools" "NimbleNest Software" "1" "0"
build_app
echo "Configure and build PogoStick"
./configure_app.sh "PogoStick" "PogoStick Software" "1" "0" "PogoStickTools" "PogoStick Software" "1" "0"
build_app
echo "Configure and build QuantumQuark"
./configure_app.sh "QuantumQuark" "QuantumQuark Software" "1" "0" "QuantumQuarkTools" "QuantumQuark Software" "1" "0"
build_app
echo "Configure and build RocketRaccoon"
./configure_app.sh "RocketRaccoon" "RocketRaccoon Software" "1" "0" "RocketRaccoonTools" "RocketRaccoon Software" "1" "0"
build_app
echo "Configure and build SonicSquirrel"
./configure_app.sh "SonicSquirrel" "SonicSquirrel Software" "1" "0" "SonicSquirrelTools" "SonicSquirrel Software" "1" "0"
build_app
echo "Configure and build TitanicTurtle"
./configure_app.sh "TitanicTurtle" "TitanicTurtle Software" "1" "0" "TitanicTurtleTools" "TitanicTurtle Software" "1" "0"
build_app
echo "Configure and build UFOUnicorn"
./configure_app.sh "UFOUnicorn" "UFOUnicorn Software" "1" "0" "UFOUnicornTools" "UFOUnicorn Software" "1" "0"
build_app
echo "Configure and build WizardWhale"
./configure_app.sh "WizardWhale" "WizardWhale Software" "1" "0" "WizardWhaleTools" "WizardWhale Software" "1" "0"
build_app
echo "Configure and build XenonXylophone"
./configure_app.sh "XenonXylophone" "XenonXylophone Software" "1" "0" "XenonXylophoneTools" "XenonXylophone Software" "1" "0"
build_app
echo "Configure and build ZanyZebra"
./configure_app.sh "ZanyZebra" "ZanyZebra Software" "1" "0" "ZanyZebraTools" "ZanyZebra Software" "1" "0"
build_app

# "Now this is not the end. It is not even the beginning of the end. But it is, perhaps, the end of the beginning." Winston Churchill, November 10, 1942
