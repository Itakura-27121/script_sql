--*************************************************************
--****** オブジェクト : ビュー [dbo].[VD_企業別売上明細改]
--****** 更新履歴 　　: 2010/11/26 新規作成 鈴木
--****** 更新履歴 　　: 2011/06/19 請求明細に不正なデータがあるので、その対応（課金区分=5で企業CDあり) 鈴木
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VD_企業別売上明細改') and sysstat & 0xf = 2)
	drop view VD_企業別売上明細改
GO

CREATE VIEW VD_企業別売上明細改

AS

-- ▼ 企業売上 ▼
SELECT WK_企業請求.企業CD
     , WK_企業請求.得意先CD 
     , M_企業.企業名称
     , NULL AS 仕入先CD
     , '' AS 仕入先名称
     , NULL AS 営業所CD
     , '' AS 営業所名称
     , NULL AS 仕入得意先CD
     , WK_請求額.請求月度
     , WK_請求額.請求金額 AS 売上額
     , WK_請求額.課金額 AS 課金額
     , WK_請求額.請求金額 - WK_請求額.課金額 AS 調整金額
     , WK_取引先件数.取引先件数
     , WK_請求額.請求書番号
  FROM (SELECT *
          FROM D_請求
         WHERE 企業区分 = 3
           --AND 契約開始日 <> ''
           --AND 契約終了日 = '9999/99/99'
           --AND 停止区分 = 0
       ) WK_企業請求
  LEFT JOIN
       M_企業
    ON WK_企業請求.企業CD = M_企業.企業CD
  LEFT JOIN
       (SELECT 企業CD
             , LEFT(利用期間自,7) AS 請求月度
             , MIN(請求書番号) AS 請求書番号
             , SUM(当月請求金額+前月課金差額) AS 請求金額
             , SUM(課金額) AS 課金額
             , COUNT(請求書番号) AS 請求先件数
          FROM D_請求書履歴
         WHERE 企業区分=3
         GROUP BY
               企業CD
             , LEFT(利用期間自,7)
       ) WK_請求額
    ON WK_企業請求.企業CD = WK_請求額.企業CD
  LEFT JOIN
       M_企業選択
    ON WK_企業請求.企業CD = M_企業選択.企業CD
  LEFT JOIN
       (SELECT 企業CD
             , COUNT(仕入先CD) AS 取引先件数
          FROM M_企業選択 
         WHERE 仕入先CD IN (SELECT 企業CD FROM D_請求 WHERE 企業区分=2 )--AND 契約開始日<>'' AND 契約終了日='9999/99/99' AND 停止区分=0) 
         GROUP BY
               企業CD
       ) WK_取引先件数
    ON WK_企業請求.企業CD = WK_取引先件数.企業CD
UNION 
-- ▼ 仕入先売上 ▼
SELECT WK_企業情報.変換企業CD AS 企業CD
     , WK_企業情報.得意先CD
     , WK_企業情報.企業名称
     , WK_仕入先請求.仕入先CD
     , WK_仕入先情報.仕入先名称
     , WK_請求額.営業所CD 営業所CD
     , M_仕入先営業所.営業所名称
     , WK_仕入先請求.得意先CD 仕入得意先CD
     , WK_請求額.請求月度
     , Ceiling(IsNull(WK_請求額.調整額, 0) * IsNull(VD_企業別按分比率.按分比率 ,WK_仕入先情報.分配比率))
       + Ceiling(IsNull(WK_請求額.企業分配課金額, 0) * IsNull(VD_企業別按分比率.按分比率 ,WK_仕入先情報.分配比率))
       + IsNull(WK_企業別請求額.請求金額,0) AS 売上額
     , Ceiling(IsNull(WK_請求額.企業分配課金額, 0) * IsNull(VD_企業別按分比率.按分比率 ,WK_仕入先情報.分配比率))
       + IsNull(WK_企業別請求額.請求金額,0) AS 課金額
     , Ceiling(IsNull(WK_請求額.調整額, 0) * IsNull(VD_企業別按分比率.按分比率 ,WK_仕入先情報.分配比率)) AS 調整金額
     , WK_仕入先情報.取引先件数
     , WK_請求額.請求書番号
  FROM (SELECT 企業CD AS 仕入先CD
             , 0 AS 営業所CD
             , 得意先CD
          FROM D_請求
         WHERE 企業区分 = 2
           --AND 契約開始日 <> ''
           --AND 契約終了日 = '9999/99/99'
           --AND 停止区分 = 0
         UNION 
        SELECT D_請求個別.企業CD AS 仕入先CD
             , D_請求個別.店舗CD AS 営業所CD
             , IsNull(D_請求個別.得意先CD, D_請求.得意先CD) AS 得意先CD
          FROM D_請求個別
          LEFT JOIN
               D_請求
            ON D_請求個別.企業区分 = D_請求.企業区分
           AND D_請求個別.企業CD   = D_請求.企業CD
         WHERE D_請求個別.企業区分 = 2
          -- AND D_請求.契約開始日 <> ''
          -- AND D_請求.契約終了日 = '9999/99/99'
          -- AND D_請求.停止区分 = 0
       ) WK_仕入先請求
  LEFT JOIN
       -- [WK_請求額]
       --   仕入先請求額の集計(当月分のみ)
       (SELECT D_請求書履歴.請求書番号
             , D_請求書履歴.企業CD AS 仕入先CD
             , D_請求書履歴.店舗CD AS 営業所CD
             , LEFT(D_請求書履歴.利用期間自,7) AS 請求月度
             , D_請求書履歴.当月請求金額
             , SUM(IsNull(TMP_企業分配課金明細.請求金額, 0)) AS 企業分配課金額
             , SUM(IsNull(TMP_企業個別課金明細.請求金額, 0)) AS 企業個別課金額
             -- 調整額 ⇒ 当月分の最終的な請求額と(企業分配課金額 + 企業個別課金額)の差 ※下限調整、値引きなど
             , D_請求書履歴.当月請求金額 - SUM(IsNull(TMP_企業分配課金明細.請求金額, 0)) - SUM(IsNull(TMP_企業個別課金明細.請求金額, 0)) AS 調整額
          FROM D_請求書履歴
          LEFT JOIN
               -- [TMP_企業分配課金明細]
               --   特定の企業と結びつかない、仕入先のみ対象とした請求額の集計
               --   この請求額は企業別に按分される
               (SELECT D_請求書履歴.請求書番号
                     , SUM(D_請求書履歴明細.請求金額) AS 請求金額
                  FROM D_請求書履歴
                  LEFT JOIN
                       D_請求書履歴明細
                    ON D_請求書履歴.請求書番号 = D_請求書履歴明細.請求書番号
                 WHERE D_請求書履歴.企業区分 = 2
                   AND D_請求書履歴明細.前月ﾌﾗｸﾞ = 0
                   AND (   (    IsNull(D_請求書履歴明細.課金区分, 0) <> 0
                            AND CASE WHEN IsNull(D_請求書履歴明細.課金区分, 0)=5 THEN 0 ELSE D_請求書履歴明細.企業CD END = 0
                            AND D_請求書履歴明細.明細ﾌﾗｸﾞ = 0)
                        OR ( D_請求書履歴明細.行番号 BETWEEN 9986 AND 9998)
                       )
                 GROUP BY
                       D_請求書履歴.請求書番号
               ) AS TMP_企業分配課金明細
            ON D_請求書履歴.請求書番号 = TMP_企業分配課金明細.請求書番号
          LEFT JOIN
               -- [TMP_企業個別課金明細]
               --   特定企業との取引により生じた請求額の集計
               (SELECT D_請求書履歴.請求書番号
                     , SUM(D_請求書履歴明細.請求金額) AS 請求金額
                  FROM D_請求書履歴
                  LEFT JOIN
                       D_請求書履歴明細
                    ON D_請求書履歴.請求書番号 = D_請求書履歴明細.請求書番号
                 WHERE D_請求書履歴.企業区分 = 2
                   AND IsNull(D_請求書履歴明細.課金区分, 0) <> 0
                   AND IsNull(D_請求書履歴明細.課金区分, 0) <> 5
                   AND D_請求書履歴明細.企業CD <> 0
                   AND D_請求書履歴明細.前月ﾌﾗｸﾞ = 0
                   AND D_請求書履歴明細.明細ﾌﾗｸﾞ = 0
                 GROUP BY
                       D_請求書履歴.請求書番号
               ) AS TMP_企業個別課金明細
            ON D_請求書履歴.請求書番号 = TMP_企業個別課金明細.請求書番号
         WHERE D_請求書履歴.企業区分 = 2
         GROUP BY
               D_請求書履歴.請求書番号
             , D_請求書履歴.企業CD
             , D_請求書履歴.店舗CD
             , LEFT(D_請求書履歴.利用期間自,7)
             , D_請求書履歴.当月請求金額
       ) WK_請求額
    ON WK_仕入先請求.仕入先CD = WK_請求額.仕入先CD
   AND WK_仕入先請求.営業所CD = WK_請求額.営業所CD
  LEFT JOIN
       M_企業選択
    ON WK_仕入先請求.仕入先CD = M_企業選択.仕入先CD
  LEFT JOIN
       -- [WK_企業別請求額]
       --   仕入先と企業の間の取引によって生じた課金額の企業別集計(当月分 + 前月再計算分)
       (SELECT 請求書番号
             , 企業CD
             , SUM(請求金額) AS 請求金額
          FROM (-- ▽ 当月分 ▽
                SELECT D_請求書履歴.請求書番号
                     , D_請求書履歴明細.企業CD
                     , SUM(IsNull(D_請求書履歴明細.請求金額, 0)) AS 請求金額
                  FROM D_請求書履歴
                  LEFT JOIN
                       D_請求書履歴明細
                    ON D_請求書履歴.請求書番号 = D_請求書履歴明細.請求書番号
                 WHERE D_請求書履歴.企業区分 = 2
                   AND D_請求書履歴明細.企業CD <> 0
                   AND D_請求書履歴明細.前月ﾌﾗｸﾞ = 0
                   AND D_請求書履歴明細.明細ﾌﾗｸﾞ = 0
                 GROUP BY
                       D_請求書履歴.請求書番号
                     , D_請求書履歴明細.企業CD
                 UNION 
                -- ▽ 前月再計算分(企業で按分) ▽
                SELECT D_請求書履歴.請求書番号
                     , VD_企業別按分比率.企業CD
                     , (D_請求書履歴.前月課金差額 * VD_企業別按分比率.按分比率) AS 請求金額
                  FROM D_請求書履歴
                  LEFT JOIN
                       VD_企業別按分比率
                    ON D_請求書履歴.請求書番号 = VD_企業別按分比率.請求書番号
                   AND VD_企業別按分比率.前月ﾌﾗｸﾞ = 1
                 WHERE D_請求書履歴.企業区分 = 2
               ) TMP_企業別請求額
         GROUP BY
               請求書番号
             , 企業CD
       ) WK_企業別請求額
    ON WK_請求額.請求書番号 = WK_企業別請求額.請求書番号
   AND M_企業選択.企業CD    = WK_企業別請求額.企業CD
  LEFT JOIN
       VD_企業別按分比率
    ON WK_請求額.請求書番号 = VD_企業別按分比率.請求書番号
   AND M_企業選択.企業CD    = VD_企業別按分比率.企業CD 
   AND VD_企業別按分比率.前月ﾌﾗｸﾞ = 0
 INNER JOIN
       (SELECT M_仕入先.仕入先CD
             , M_仕入先.仕入先名称
             , COUNT(企業CD) AS 取引先件数
             -- 分配比率 ⇒ 按分比率が存在しない場合(いずれの企業にも実績が存在しない)取引のある企業全てに分配する
             , CASE WHEN COUNT(企業CD) = 0 THEN 1 ELSE (1.0 / COUNT(企業CD)) END AS 分配比率
          FROM M_仕入先
          LEFT JOIN
               M_企業選択
            ON M_仕入先.仕入先CD = M_企業選択.仕入先CD
         WHERE M_企業選択.企業CD IN (SELECT 企業CD FROM D_請求 WHERE 企業区分=3 )--AND 契約開始日<>'' AND 契約終了日='9999/99/99') 
         GROUP BY
               M_仕入先.仕入先CD
             , M_仕入先.仕入先名称
       ) WK_仕入先情報
    ON M_企業選択.仕入先CD = WK_仕入先情報.仕入先CD
 INNER JOIN
       (SELECT D_請求.企業CD
             , CASE WHEN D_請求.上位企業CD = 0 THEN D_請求.企業CD ELSE D_請求.上位企業CD END AS 変換企業CD
             , D_請求.得意先CD
             , M_企業.企業名称
          FROM D_請求
          LEFT JOIN
               M_企業
            ON D_請求.企業CD = M_企業.企業CD
         WHERE 企業区分 = 3
           --AND 契約開始日 <> ''
           --AND 契約終了日 = '9999/99/99'
           --AND 停止区分 = 0
       ) WK_企業情報
    ON M_企業選択.企業CD = WK_企業情報.企業CD
  LEFT JOIN M_仕入先営業所
    ON WK_請求額.仕入先CD = M_仕入先営業所.仕入先CD
   AND WK_請求額.営業所CD = M_仕入先営業所.営業所CD


GO