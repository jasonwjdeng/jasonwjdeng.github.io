---
title: 用N皇后问题跟2025 say goodbye！
date: 2025-12-31
---

# 用N皇后问题跟2025 say goodbye！

---
date: 2025-12-31
---

代码如诗，你我皆为诗人。大家好，我是水哥，一个在软件开发领域深耕多年的资深工程师。

今天是 2025 年最后一天，但现在我不想做年终总结，只想随便写些东西。

今年对于我来说又是一个特殊的年份。我看了一些书，做了一些新的尝试。最近却迷上了刷 LeetCode。之前还鄙视觉得这玩意除了面试没啥用，但现在发现每天靠它动动脑筋也挺好玩的。一天不解决几道问题就像那天没喝咖啡一样，浑身不自在。这玩意能上瘾，这不就多巴胺嘛。

今天我又解决了几个跟回溯算法有关的问题，其中一个便是 N 皇后问题。

回溯的代码模版理解了就基本通杀类似的问题了，b 站有不少大神的视频。一开始我也是从解决组合和排列问题开始理解回溯的思想。N 皇后难度为困难级别，但是一样可以通过套模版解决。难度跟组合和排列比较，只是复杂在对集合的筛选条件和输出格式化上。我第一版的解答用了不到十分钟就做出来了，后来看了别人的答案做了少许优化。下面是完整代码：

```java
public List<List<String>> solveNQueens(int n) {
  // 初始化结果容器
  List<List<String>> result = new ArrayList<>();
  // 初始化每次选择的路径
  char[][] chessboard = new char[n][n];
  for (char[] chars : chessboard) {
    Arrays.fill(chars, '.');
  }
  // 从第一行开始搜索
  backtracking(n, 0, result, chessboard);
  return result;
}

private void backtracking(int n, int row, List<List<String>> result, char[][] chessboard) {
  // 当检索完所有行就输出一个结果
  if (row == n) {
    result.add(arrayToList(chessboard));
    return;
  }
  // 搜索第row行所有可行方案
  for (int col = 0; col < n; col++) {
    if (isValid(n, col, row, chessboard)) {
      // 在当前位置(row,col)放置Q
      chessboard[row][col] = 'Q';
      // 从下一行开始搜索
      backtracking(n, row + 1, result, chessboard);
      // 撤销在当前位置(row,col)放置Q
      chessboard[row][col] = '.';
    }
  }
}

// 格式化输出内容
private List<String> arrayToList(char[][] chessboard) {
  List<String> list = new ArrayList<>();
  for (char[] chars : chessboard) {
    list.add(new String(chars));
  }
  return list;
}

private boolean isValid(int n, int col, int row, char[][] chessboard) {
  // 检查之前的行，同一列是否有Q
  for (int r = 0; r < row; r++) {
    if (chessboard[r][col] == 'Q') return false;
  }
  // 检查之前的行，当前位置往左上角45度斜线是否有Q
  for (int r = row - 1, c = col - 1; r >= 0 && c >= 0; r--, c--) {
    if (chessboard[r][c] == 'Q') return false;
  }
  // 检查之前的行，当前位置往右上角45度斜线是否有Q
  for (int r = row - 1, c = col + 1; r >= 0 && c < n; r--, c++) {
    if (chessboard[r][c] == 'Q') return false;
  }
  return true;
}
```

参考

<https://leetcode.cn/problems/n-queens/>

---

> 如果您在技术探索的旅途中偶遇了这篇文章，水哥感到十分荣幸。感谢您抽出宝贵时间阅读至此。
>
> 若您觉得有所收获，不妨**点赞、分享**，让更多人一同受益。您的支持是我前进的动力。
>
> 想了解**精粹的软件开发技术、前沿的云计算实践、高效的敏捷管理策略**，敬请关注我（**码农水哥**），一起探索技术深度，享受敏捷之美。
