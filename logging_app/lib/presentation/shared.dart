import 'package:flutter/material.dart';

const pine = Color(0xff124c43);
const paper = Color(0xfff5f7f4);
const gap = SizedBox(height: 20);

Widget action(Widget child) => SafeArea(
  top: false,
  child: Padding(
    padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
    child: child,
  ),
);
