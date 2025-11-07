import 'package:flutter/cupertino.dart';

class statemanagement extends ChangeNotifier
{
int flag=0;
int loginstate=0;
void setflag(int value)
{
  flag=value;
  notifyListeners();
}
void setloginstate(int value)
{
  loginstate=value;
  notifyListeners();
}
}