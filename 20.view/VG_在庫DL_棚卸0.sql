--*************************************************************
--****** オブジェクト : ビュー [dbo].[VG_在庫DL_棚卸0]
--****** 備考         : レシピ展開区分＝0（レシピ展開しない）専用
--****** 更新履歴     : Rev 14.11.5  新規作成 鈴木
--*************************************************************
if exists (select * from sysobjects where id = object_id('VG_在庫DL_棚卸0') and sysstat & 0xf = 2)
	drop view VG_在庫DL_棚卸0
GO

CREATE VIEW VG_在庫DL_棚卸0

AS

/*****************************************************
                       SELECT
 *****************************************************/
SELECT G_棚卸F.企業CD
     , VG_在庫DL_企業店舗食材.企業名称
     , VG_在庫DL_企業店舗食材.地区CD
     , M_地区.地区名称
     , VG_在庫DL_企業店舗食材.業態CD
     , M_業態.業態名称
     , G_棚卸F.店舗CD
     , VG_在庫DL_企業店舗食材.自社管理店舗CD
     , VG_在庫DL_企業店舗食材.店舗名称
     , G_棚卸F.部門CD
     , IsNull(M_部門.部門名称, '') AS 部門名称
     , G_棚卸F.年月日 AS 棚卸日
     --▽▽▽ 棚卸食材情報 ▽▽▽
     , VG_在庫DL_企業店舗食材.大分類CD
     , M_大分類.大分類名称
     , VG_在庫DL_企業店舗食材.中分類CD
     , IsNull(M_中分類.中分類名称, '') AS 中分類名称
     , G_棚卸F.企業食材CD AS 食材CD
     , VG_在庫DL_企業店舗食材.企業食材名称 AS 食材名称
     , VG_在庫DL_企業店舗食材.半製品区分
     , G_棚卸F.棚卸数量
     , IsNull(M_中間棚卸単位.単位名称, M_棚卸単位.単位名称) AS 棚卸数量単位
     , G_棚卸F.変換倍率
     , G_棚卸F.[棚卸数量（単価単位）]
     , M_棚卸単位.単位名称 AS 単価単位
     , G_棚卸F.棚卸単価
     , G_棚卸F.棚卸金額
     , G_棚卸F.更新日付

/*****************************************************
                       FROM
 *****************************************************/ 
/*
『G_中間棚卸F』が存在する場合はそちらを優先
存在しない場合は『G_棚卸F』を利用
*/
  FROM (SELECT 企業CD
             , 店舗CD
             , 部門CD
             , 年月日
             , 企業食材CD
             , 棚卸数 AS 棚卸数量
             , 棚卸金額
             , 棚卸単価
             , 1 AS 変換倍率
             , NULL AS 単位CD
             , 棚卸数 AS [棚卸数量（単価単位）]
             , 更新日付
          FROM G_棚卸F WITH(NOLOCK)
         WHERE NOT EXISTS
               (SELECT *
                  FROM G_中間棚卸F
                 WHERE G_中間棚卸F.企業CD = G_棚卸F.企業CD
                   AND G_中間棚卸F.店舗CD = G_棚卸F.店舗CD
                   AND G_中間棚卸F.部門CD = G_棚卸F.部門CD
                   AND G_中間棚卸F.年月日 = G_棚卸F.年月日
                   AND G_中間棚卸F.企業食材CD = G_棚卸F.企業食材CD
               )
         UNION ALL
        SELECT 企業CD
             , 店舗CD
             , 部門CD
             , 年月日
             , 企業食材CD
             , 棚卸数 AS 棚卸数量
             , 棚卸金額
             , 棚卸単価
             , 変換倍率
             , 単位CD
             , CASE WHEN 変換倍率 = 0 
                    THEN 0
                    ELSE (棚卸数 / 変換倍率)
                END AS [棚卸数量（単価単位）]
             , 更新日付
          FROM G_中間棚卸F WITH(NOLOCK)
       ) G_棚卸F

/*****************************************************
                       JOIN
 *****************************************************/

--▽▽▽ 棚卸食材情報取得 ▽▽▽
 INNER JOIN
       VG_在庫DL_企業店舗食材
    ON VG_在庫DL_企業店舗食材.企業CD     = G_棚卸F.企業CD
   AND VG_在庫DL_企業店舗食材.店舗CD     = G_棚卸F.店舗CD
   AND VG_在庫DL_企業店舗食材.企業食材CD = G_棚卸F.企業食材CD
  LEFT JOIN
       M_大分類 WITH(NOLOCK)
    ON M_大分類.企業CD = G_棚卸F.企業CD
   AND M_大分類.大分類CD = VG_在庫DL_企業店舗食材.大分類CD
  LEFT JOIN
       M_中分類 WITH(NOLOCK)
    ON M_中分類.企業CD = G_棚卸F.企業CD
   AND M_中分類.大分類CD = VG_在庫DL_企業店舗食材.大分類CD
   AND M_中分類.中分類CD = VG_在庫DL_企業店舗食材.中分類CD

--▽▽▽ その他マスタ取得 ▽▽▽
  LEFT JOIN
       M_部門 WITH(NOLOCK)
    ON M_部門.企業CD = G_棚卸F.企業CD
   AND M_部門.店舗CD = G_棚卸F.店舗CD
   AND M_部門.部門CD = G_棚卸F.部門CD
  LEFT JOIN
       M_業態 WITH(NOLOCK)
    ON M_業態.企業CD = G_棚卸F.企業CD
   AND M_業態.業態CD = VG_在庫DL_企業店舗食材.業態CD
  LEFT JOIN
       M_地区 WITH(NOLOCK)
    ON M_地区.企業CD = G_棚卸F.企業CD
   AND M_地区.地区CD = VG_在庫DL_企業店舗食材.地区CD
  LEFT JOIN
       M_単位 M_中間棚卸単位 WITH(NOLOCK)
    ON M_中間棚卸単位.単位CD = G_棚卸F.単位CD
  LEFT JOIN
       M_単位 M_棚卸単位 WITH(NOLOCK)
    ON CASE WHEN VG_在庫DL_企業店舗食材.半製品区分 = 1
            THEN VG_在庫DL_企業店舗食材.本部在庫単位
            ELSE CASE WHEN VG_在庫DL_企業店舗食材.新仕入先開始日 > G_棚卸F.年月日
                      THEN VG_在庫DL_企業店舗食材.単価単位
                      ELSE VG_在庫DL_企業店舗食材.新単価単位
                  END
             END = M_棚卸単位.単位CD

/*****************************************************
                       WHERE
 *****************************************************/



GO

