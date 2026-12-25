package uihx.test;

import uihx.core.Theme;

/** A made-up product look. It shows that the values belong to the product. */
class ExampleTheme {
  public static final THEME:Theme = {
    light: {
      background: "#eef1f0", surface: "#ffffff", raised: "#f4f7f6", border: "#cfd8d5", controlBorder: "#5f7570",
      text: "#10201c", mutedText: "#41544f", accent: "#0b5c74", onAccent: "#ffffff", focus: "#10201c",
      success: {text: "#136845", surface: "#dcf3e7"},
      warning: {text: "#7d4a00", surface: "#fbeacd"},
      danger: {text: "#ad2218", surface: "#fde3df"}
    },
    dark: {
      background: "#0f1a18", surface: "#182623", raised: "#21322e", border: "#33463f", controlBorder: "#7b958d",
      text: "#eff7f4", mutedText: "#b0c4bd", accent: "#8ad4ea", onAccent: "#0f1a18", focus: "#ffe27a",
      success: {text: "#6fdaa5", surface: "#153a33"},
      warning: {text: "#f5bd6b", surface: "#40301a"},
      danger: {text: "#ff9a8f", surface: "#4a1f24"}
    }
  };
}
