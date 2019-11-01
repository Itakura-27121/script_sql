--*************************************************************
--****** オブジェクト : ビュー [dbo].[VD_企業別按分比率]
--****** 更新履歴 　　: 2010/11/26 新規作成 鈴木
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VD_企業別按分比率') and sysstat & 0xf = 2)
	drop view VD_企業別按分比率
GO

CREATE VIEW VD_企業別按分比率

AS

-- ▽ 当月分の企業別明細から求める按分比率
SELECT WK_対象請求書.請求書番号
     , WK_取引企業.企業CD
     , CASE WHEN WK_企業別請求額計.実績企業件数 = 0
            THEN (1.0 / WK_取引企業件数.取引企業件数)
            ELSE CASE WHEN IsNull(WK_企業別請求額.請求額, 0) = 0 THEN 0 ELSE (WK_企業別請求額.請求額 / WK_企業別請求額計.請求額) END
        END AS 按分比率
     , 0 AS 前月ﾌﾗｸﾞ
  FROM (SELECT 企業CD AS 仕入先CD
             , 請求書番号
          FROM D_請求書履歴
         WHERE 企業区分 = 2
       ) WK_対象請求書
  LEFT JOIN
       (SELECT M_仕入先.仕入先CD
             , COUNT(M_企業選択.企業CD) AS 取引企業件数
          FROM M_仕入先
          LEFT JOIN
               M_企業選択
            ON M_仕入先.仕入先CD = M_企業選択.仕入先CD
           AND M_企業選択.企業CD IN (SELECT 企業CD FROM D_請求 WHERE 企業区分=3 AND 契約開始日<>'' AND 契約終了日='9999/99/99')
         GROUP BY
               M_仕入先.仕入先CD
       ) WK_取引企業件数
    ON WK_対象請求書.仕入先CD = WK_取引企業件数.仕入先CD
  LEFT JOIN
       (SELECT 仕入先CD
             , 企業CD
          FROM M_企業選択
         WHERE 企業CD IN (SELECT 企業CD FROM D_請求 WHERE 企業区分=3 AND 契約開始日<>'' AND 契約終了日='9999/99/99')
       ) WK_取引企業
    ON WK_対象請求書.仕入先CD = WK_取引企業.仕入先CD
  LEFT JOIN
       (SELECT D_請求書履歴.請求書番号
             , COUNT(D_請求書履歴明細.企業CD) AS 実績企業件数
             , SUM(IsNull(D_請求書履歴明細.元請求金額, 0)) AS 請求額
          FROM D_請求書履歴
          LEFT JOIN
               D_請求書履歴明細
            ON D_請求書履歴.請求書番号 = D_請求書履歴明細.請求書番号
           AND D_請求書履歴明細.企業CD <> 0
           AND D_請求書履歴明細.前月ﾌﾗｸﾞ = 0
           AND IsNull(D_請求書履歴明細.元請求金額, 0) <> 0
         WHERE D_請求書履歴.企業区分 = 2
         GROUP BY
               D_請求書履歴.請求書番号
       ) WK_企業別請求額計
    ON WK_対象請求書.請求書番号 = WK_企業別請求額計.請求書番号
  LEFT JOIN
       (SELECT D_請求書履歴.請求書番号
             , D_請求書履歴明細.企業CD
             , SUM(IsNull(D_請求書履歴明細.元請求金額, 0)) AS 請求額
          FROM D_請求書履歴
          LEFT JOIN
               D_請求書履歴明細
            ON D_請求書履歴.請求書番号 = D_請求書履歴明細.請求書番号
         WHERE D_請求書履歴.企業区分 = 2
           AND D_請求書履歴明細.企業CD <> 0
           AND D_請求書履歴明細.前月ﾌﾗｸﾞ = 0
           AND IsNull(D_請求書履歴明細.元請求金額, 0) <> 0
         GROUP BY
               D_請求書履歴.請求書番号
             , D_請求書履歴明細.企業CD
       ) WK_企業別請求額
    ON WK_対象請求書.請求書番号 = WK_企業別請求額.請求書番号
   AND WK_取引企業.企業CD = WK_企業別請求額.企業CD
 WHERE WK_取引企業件数.取引企業件数 > 0

 UNION 

-- ▽ 前月再計算分の企業別明細から求める按分比率
SELECT WK_対象請求書.請求書番号
     , WK_取引企業.企業CD
     , CASE WHEN WK_企業別請求額計.実績企業件数 = 0
            THEN (1.0 / WK_取引企業件数.取引企業件数)
            ELSE CASE WHEN IsNull(WK_企業別請求額.請求額, 0) = 0 THEN 0 ELSE (WK_企業別請求額.請求額 / WK_企業別請求額計.請求額) END
        END AS 按分比率
     , 1 AS 前月ﾌﾗｸﾞ
  FROM (SELECT 企業CD AS 仕入先CD
             , 請求書番号
          FROM D_請求書履歴
         WHERE 企業区分 = 2
       ) WK_対象請求書
  LEFT JOIN
       (SELECT M_仕入先.仕入先CD
             , COUNT(M_企業選択.企業CD) AS 取引企業件数
          FROM M_仕入先
          LEFT JOIN
               M_企業選択
            ON M_仕入先.仕入先CD = M_企業選択.仕入先CD
           AND M_企業選択.企業CD IN (SELECT 企業CD FROM D_請求 WHERE 企業区分=3 AND 契約開始日<>'' AND 契約終了日='9999/99/99')
         GROUP BY
               M_仕入先.仕入先CD
       ) WK_取引企業件数
    ON WK_対象請求書.仕入先CD = WK_取引企業件数.仕入先CD
  LEFT JOIN
       (SELECT 仕入先CD
             , 企業CD
          FROM M_企業選択
         WHERE 企業CD IN (SELECT 企業CD FROM D_請求 WHERE 企業区分=3 AND 契約開始日<>'' AND 契約終了日='9999/99/99')
       ) WK_取引企業
    ON WK_対象請求書.仕入先CD = WK_取引企業.仕入先CD
  LEFT JOIN
       (SELECT D_請求書履歴.請求書番号
             , COUNT(D_請求書履歴明細.企業CD) AS 実績企業件数
             , IsNull(SUM(D_請求書履歴明細.明細金額 * D_請求書履歴明細.単価料率), 0) AS 請求額
          FROM D_請求書履歴
          LEFT JOIN
               D_請求書履歴明細
            ON D_請求書履歴.請求書番号 = D_請求書履歴明細.請求書番号
           AND D_請求書履歴明細.企業CD <> 0
           AND D_請求書履歴明細.前月ﾌﾗｸﾞ = 1
           AND D_請求書履歴明細.明細金額 <> 0
           AND D_請求書履歴明細.単価料率 <> 0
         WHERE D_請求書履歴.企業区分 = 2
         GROUP BY
               D_請求書履歴.請求書番号
       ) WK_企業別請求額計
    ON WK_対象請求書.請求書番号 = WK_企業別請求額計.請求書番号
  LEFT JOIN
       (SELECT D_請求書履歴.請求書番号
             , D_請求書履歴明細.企業CD
             , IsNull(SUM(D_請求書履歴明細.明細金額 * D_請求書履歴明細.単価料率), 0) AS 請求額
          FROM D_請求書履歴
          LEFT JOIN
               D_請求書履歴明細
            ON D_請求書履歴.請求書番号 = D_請求書履歴明細.請求書番号
         WHERE D_請求書履歴.企業区分 = 2
           AND D_請求書履歴明細.企業CD <> 0
           AND D_請求書履歴明細.前月ﾌﾗｸﾞ = 1
           AND D_請求書履歴明細.明細金額 <> 0
           AND D_請求書履歴明細.単価料率 <> 0
         GROUP BY
               D_請求書履歴.請求書番号
             , D_請求書履歴明細.企業CD
       ) WK_企業別請求額
    ON WK_対象請求書.請求書番号 = WK_企業別請求額.請求書番号
   AND WK_取引企業.企業CD = WK_企業別請求額.企業CD
 WHERE WK_取引企業件数.取引企業件数 > 0


GO