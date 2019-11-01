--*************************************************************
--****** オブジェクト : ビュー [dbo].[VG_在庫DL_売上出庫2]
--****** 備考         : レシピ展開区分＝2（レシピ展開を実施：自動生産半製品も展開）専用
--****** 更新履歴     : Rev 14.11.5  新規作成 鈴木
--*************************************************************
if exists (select * from sysobjects where id = object_id('VG_在庫DL_売上出庫2') and sysstat & 0xf = 2)
	drop view VG_在庫DL_売上出庫2
GO

CREATE VIEW VG_在庫DL_売上出庫2

AS

/*****************************************************
                       SELECT
 *****************************************************/
SELECT G_出庫F.企業CD
     , VG_在庫DL_企業店舗食材.企業名称
     , VG_在庫DL_企業店舗食材.地区CD
     , M_地区.地区名称
     , VG_在庫DL_企業店舗食材.業態CD
     , M_業態.業態名称
     , G_出庫F.店舗CD
     , VG_在庫DL_企業店舗食材.自社管理店舗CD
     , VG_在庫DL_企業店舗食材.店舗名称
     , G_出庫F.部門CD
     , IsNull(M_部門.部門名称, '') AS 部門名称
     , G_出庫F.出庫日 AS 売上日
     --▽▽▽ 売上ﾒﾆｭｰ情報 ▽▽▽
     , CASE WHEN VG_在庫DL_企業店舗ﾒﾆｭｰ.新予約日 > G_出庫F.出庫日 THEN VG_在庫DL_企業店舗ﾒﾆｭｰ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD   ELSE VG_在庫DL_企業店舗ﾒﾆｭｰ.新ﾒﾆｭｰｸﾞﾙｰﾌﾟCD   END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
     , CASE WHEN VG_在庫DL_企業店舗ﾒﾆｭｰ.新予約日 > G_出庫F.出庫日 THEN VG_在庫DL_企業店舗ﾒﾆｭｰ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 ELSE VG_在庫DL_企業店舗ﾒﾆｭｰ.新ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称
     , CASE WHEN VG_在庫DL_企業店舗ﾒﾆｭｰ.新予約日 > G_出庫F.出庫日 THEN VG_在庫DL_企業店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD     ELSE VG_在庫DL_企業店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD     END AS ﾒﾆｭｰ部門CD
     , CASE WHEN VG_在庫DL_企業店舗ﾒﾆｭｰ.新予約日 > G_出庫F.出庫日 THEN VG_在庫DL_企業店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門名称   ELSE VG_在庫DL_企業店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門名称   END AS ﾒﾆｭｰ部門名称
     , G_出庫F.ﾒﾆｭｰCD
     , CASE WHEN VG_在庫DL_企業店舗ﾒﾆｭｰ.新予約日 > G_出庫F.出庫日 THEN VG_在庫DL_企業店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称       ELSE VG_在庫DL_企業店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称       END AS ﾒﾆｭｰ名称
     , IsNull(A_日別ﾒﾆｭｰF.売上数量, 0) + IsNull(BK_A_日別ﾒﾆｭｰF.売上数量, 0) AS 売上数量
     --▽▽▽ 出庫食材情報 ▽▽▽
     , VG_在庫DL_企業店舗食材.大分類CD AS 出庫食材大分類CD
     , M_大分類.大分類名称 AS 出庫食材大分類名称
     , VG_在庫DL_企業店舗食材.中分類CD AS 出庫食材中分類CD
     , IsNull(M_中分類.中分類名称, '') AS 出庫食材中分類名称
     , G_出庫F.企業食材CD AS 出庫食材CD
     , VG_在庫DL_企業店舗食材.企業食材名称 AS 出庫食材名称
     , VG_在庫DL_企業店舗食材.半製品区分 AS 出庫食材半製品区分
     , G_出庫F.出庫数量
     , M_単位.単位名称 AS 出庫食材単位
     , G_出庫F.出庫単価
     , G_出庫F.出庫金額
     , G_出庫F.更新日付

/*****************************************************
                       FROM
 *****************************************************/
/*
全出庫食材のうち、自動生産されている食材は抽出対象外とする
*/
  FROM (SELECT WK_出庫.企業CD
             , WK_出庫.店舗CD
             , WK_出庫.部門CD
             , WK_出庫.出庫日
             , WK_出庫.ﾒﾆｭｰCD
             , WK_出庫.企業食材CD
             , SUM(WK_出庫.出庫数量) AS 出庫数量
             , SUM(WK_出庫.出庫金額) AS 出庫金額
             , WK_出庫.出庫単価
             , WK_出庫.更新日付
          FROM (SELECT G_出庫F.企業CD
                     , G_出庫F.店舗CD
                     , G_出庫F.部門CD
                     , G_出庫F.出庫日
                     , G_出庫F.ﾒﾆｭｰCD
                     , G_出庫F.企業食材CD
                     , G_出庫F.出庫数量
                     , G_出庫F.出庫金額
                     , G_出庫F.出庫単価
                     , G_出庫F.更新日付
                  FROM G_出庫F WITH(NOLOCK)
                 WHERE G_出庫F.出庫区分 = 0 --売上出庫
                 UNION ALL
                SELECT G_自動生産F_売上出庫.企業CD
                     , G_自動生産F_売上出庫.店舗CD
                     , G_自動生産F_売上出庫.部門CD
                     , G_自動生産F_売上出庫.生産日 AS 出庫日
                     , G_自動生産F_売上出庫.ﾒﾆｭｰCD
                     , G_自動生産F_売上出庫.企業食材CD
                     , G_自動生産F_売上出庫.数量 AS 出庫数量
                     , G_自動生産F_売上出庫.金額 AS 出庫金額
                     , G_自動生産F_売上出庫.単価 AS 出庫単価
                     , G_自動生産F_売上出庫.更新日付
                  FROM G_自動生産F_売上出庫 WITH(NOLOCK)
                 WHERE G_自動生産F_売上出庫.入出庫区分 = 2--出庫のみ
               ) WK_出庫

         WHERE NOT EXISTS --自動生産入庫が存在する食材は除外
                (SELECT *
                   FROM G_自動生産F_売上出庫 G_自動生産F_売上出庫_入庫 WITH(NOLOCK)
                  WHERE G_自動生産F_売上出庫_入庫.企業CD     = WK_出庫.企業CD
                    AND G_自動生産F_売上出庫_入庫.店舗CD     = WK_出庫.店舗CD
                    AND G_自動生産F_売上出庫_入庫.部門CD     = WK_出庫.部門CD
                    AND G_自動生産F_売上出庫_入庫.生産日     = WK_出庫.出庫日
                    AND G_自動生産F_売上出庫_入庫.ﾒﾆｭｰCD     = WK_出庫.ﾒﾆｭｰCD
                    AND G_自動生産F_売上出庫_入庫.企業食材CD = WK_出庫.企業食材CD
                    AND G_自動生産F_売上出庫_入庫.入出庫区分 = 1--入庫
                )
         GROUP BY
               WK_出庫.企業CD
             , WK_出庫.店舗CD
             , WK_出庫.部門CD
             , WK_出庫.出庫日
             , WK_出庫.ﾒﾆｭｰCD
             , WK_出庫.企業食材CD
             , WK_出庫.出庫単価
             , WK_出庫.更新日付
       ) G_出庫F

/*****************************************************
                       JOIN
 *****************************************************/

--▽▽▽ 売上情報を取得 ▽▽▽
  LEFT JOIN
       (SELECT 企業CD
             , 店舗CD
             , 売上日
             , ﾒﾆｭｰCD
             , SUM(数量) AS 売上数量
          FROM A_日別ﾒﾆｭｰF WITH(NOLOCK)
         GROUP BY
               企業CD
             , 店舗CD
             , 売上日
             , ﾒﾆｭｰCD
       ) A_日別ﾒﾆｭｰF
    ON A_日別ﾒﾆｭｰF.企業CD = G_出庫F.企業CD
   AND A_日別ﾒﾆｭｰF.店舗CD = G_出庫F.店舗CD
   AND A_日別ﾒﾆｭｰF.売上日 = G_出庫F.出庫日
   AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = G_出庫F.ﾒﾆｭｰCD
  LEFT JOIN
       (SELECT 企業CD
             , 店舗CD
             , 売上日
             , ﾒﾆｭｰCD
             , SUM(数量) AS 売上数量
          FROM BK_A_日別ﾒﾆｭｰF WITH(NOLOCK)
         GROUP BY
               企業CD
             , 店舗CD
             , 売上日
             , ﾒﾆｭｰCD
       ) BK_A_日別ﾒﾆｭｰF
    ON BK_A_日別ﾒﾆｭｰF.企業CD = G_出庫F.企業CD
   AND BK_A_日別ﾒﾆｭｰF.店舗CD = G_出庫F.店舗CD
   AND BK_A_日別ﾒﾆｭｰF.売上日 = G_出庫F.出庫日
   AND BK_A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = G_出庫F.ﾒﾆｭｰCD

--▽▽▽ 売上ﾒﾆｭｰ情報を取得 ▽▽▽
  LEFT JOIN
       VG_在庫DL_企業店舗ﾒﾆｭｰ
    ON VG_在庫DL_企業店舗ﾒﾆｭｰ.企業CD = G_出庫F.企業CD
   AND VG_在庫DL_企業店舗ﾒﾆｭｰ.店舗CD = G_出庫F.店舗CD
   AND VG_在庫DL_企業店舗ﾒﾆｭｰ.ﾒﾆｭｰCD = G_出庫F.ﾒﾆｭｰCD

--▽▽▽ 出庫食材情報を取得 ▽▽▽
 INNER JOIN
       VG_在庫DL_企業店舗食材
    ON VG_在庫DL_企業店舗食材.企業CD = G_出庫F.企業CD
   AND VG_在庫DL_企業店舗食材.店舗CD = G_出庫F.店舗CD
   AND VG_在庫DL_企業店舗食材.企業食材CD = G_出庫F.企業食材CD
  LEFT JOIN
       M_大分類 WITH(NOLOCK)
    ON M_大分類.企業CD = G_出庫F.企業CD
   AND M_大分類.大分類CD = VG_在庫DL_企業店舗食材.大分類CD
  LEFT JOIN
       M_中分類 WITH(NOLOCK)
    ON M_中分類.企業CD = G_出庫F.企業CD
   AND M_中分類.大分類CD = VG_在庫DL_企業店舗食材.大分類CD
   AND M_中分類.中分類CD = VG_在庫DL_企業店舗食材.中分類CD
  LEFT JOIN
       M_単位 WITH(NOLOCK)
    ON CASE WHEN VG_在庫DL_企業店舗食材.半製品区分 = 1
            THEN VG_在庫DL_企業店舗食材.本部在庫単位
            ELSE CASE WHEN VG_在庫DL_企業店舗食材.新仕入先開始日 > G_出庫F.出庫日
                      THEN VG_在庫DL_企業店舗食材.単価単位
                      ELSE VG_在庫DL_企業店舗食材.新単価単位
                  END
        END = M_単位.単位CD

--▽▽▽ その他マスタを取得 ▽▽▽
  LEFT JOIN
       M_部門 WITH(NOLOCK)
    ON M_部門.企業CD = G_出庫F.企業CD
   AND M_部門.店舗CD = G_出庫F.店舗CD
   AND M_部門.部門CD = G_出庫F.部門CD
  LEFT JOIN
       M_業態 WITH(NOLOCK)
    ON M_業態.企業CD = G_出庫F.企業CD
   AND M_業態.業態CD = VG_在庫DL_企業店舗食材.業態CD
  LEFT JOIN
       M_地区 WITH(NOLOCK)
    ON M_地区.企業CD = G_出庫F.企業CD
   AND M_地区.地区CD = VG_在庫DL_企業店舗食材.地区CD


/*****************************************************
                       WHERE
 *****************************************************/


GO

