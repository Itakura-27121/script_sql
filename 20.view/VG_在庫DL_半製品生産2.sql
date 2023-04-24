--*************************************************************
--****** オブジェクト : ビュー [dbo].[VG_在庫DL_半製品生産2]
--****** 備考         : レシピ展開区分＝1（レシピ展開を実施）専用
--****** 更新履歴     : Rev 14.11.5  新規作成 鈴木
--*************************************************************
if exists (select * from sysobjects where id = object_id('VG_在庫DL_半製品生産2') and sysstat & 0xf = 2)
	drop view VG_在庫DL_半製品生産2
GO

CREATE VIEW VG_在庫DL_半製品生産2

AS

/*****************************************************
                       SELECT
 *****************************************************/
SELECT G_生産入庫F.企業CD
     , VG_在庫DL_企業店舗食材.企業名称
     , VG_在庫DL_企業店舗食材.地区CD
     , M_地区.地区名称
     , VG_在庫DL_企業店舗食材.業態CD
     , M_業態.業態名称
     , G_生産入庫F.店舗CD
     , VG_在庫DL_企業店舗食材.自社管理店舗CD
     , VG_在庫DL_企業店舗食材.店舗名称
     , G_生産入庫F.部門CD
     , IsNull(M_部門.部門名称, '') AS 部門名称
     , G_生産入庫F.生産日
     --▽▽▽ 生産半製品情報 ▽▽▽
     , M_企業食材.大分類CD AS 生産半製品大分類CD
     , M_生産半製品大分類.大分類名称 AS 生産半製品大分類名称
     , M_企業食材.中分類CD AS 生産半製品中分類CD
     , IsNull(M_生産半製品中分類.中分類名称, 0) AS 生産半製品中分類名称
     , G_生産入庫F.企業食材CD AS 生産半製品食材CD
     , M_企業食材.企業食材名称 AS 生産半製品食材名称
     , M_レシピ.レシピ登録数 AS 生産半製品レシピ登録数量
     , G_生産入庫F.入庫数量 AS 生産数量
     , M_生産半製品単位.単位名称 AS 生産数量単位
     , G_生産入庫F.入庫単価 AS 生産単価
     , G_生産入庫F.入庫金額 AS 生産金額
     --▽▽▽ 出庫情報（レシピ展開しない場合はNULLを出力） ▽▽▽
     , VG_在庫DL_企業店舗食材.大分類CD AS 出庫食材大分類CD
     , M_大分類.大分類名称 AS 出庫食材大分類名称
     , VG_在庫DL_企業店舗食材.中分類CD AS 出庫食材中分類CD
     , IsNull(M_中分類.中分類名称, '') AS 出庫食材中分類名称
     , G_出庫F.企業食材CD AS 出庫食材CD
     , VG_在庫DL_企業店舗食材.企業食材名称 AS 出庫食材名称
     , VG_在庫DL_企業店舗食材.半製品区分 AS 出庫食材半製品区分
     , G_出庫F.出庫数量 AS 出庫食材数量
     , M_単位.単位名称 AS 出庫食材数量単位
     , G_出庫F.出庫単価 AS 出庫食材単価
     , G_出庫F.出庫金額 AS 出庫食材金額
     , G_出庫F.更新日付

/*****************************************************
                       FROM
 *****************************************************/
  FROM G_生産入庫F
  LEFT JOIN
       (SELECT 企業CD
             , 店舗CD
             , 部門CD
             , 生産日
             , 半製品企業食材CD
             , 企業食材CD
             , SUM(出庫数量) AS 出庫数量
             , SUM(出庫金額) AS 出庫金額
             , 出庫単価
             , MAX(更新日付) AS 更新日付
          FROM (SELECT 企業CD
                     , 店舗CD
                     , 部門CD
                     , 出庫日 AS 生産日
                     , ﾒﾆｭｰCD AS 半製品企業食材CD
                     , 企業食材CD
                     , 出庫数量
                     , 出庫金額
                     , 出庫単価
                     , 更新日付
                  FROM G_出庫F WITH(NOLOCK)
                 WHERE 出庫区分 = 2
                   AND IsNull(ﾒﾆｭｰCD, '') <> ''
                 UNION ALL
                SELECT 企業CD
                     , 店舗CD
                     , 部門CD
                     , 生産日
                     , 半製品企業食材CD
                     , 企業食材CD
                     , CASE WHEN 入出庫区分 = 1 THEN -1 ELSE 1 END * 数量 AS 出庫数量
                     , CASE WHEN 入出庫区分 = 1 THEN -1 ELSE 1 END * 金額 AS 出庫金額
                     , 単価
                     , 更新日付
                  FROM G_自動生産F_生産 WITH(NOLOCK)
               ) WK_生産出庫F
         GROUP BY
               企業CD
             , 店舗CD
             , 部門CD
             , 生産日
             , 半製品企業食材CD
             , 企業食材CD
             , 出庫単価
        HAVING SUM(出庫数量) <> 0
       ) G_出庫F
    ON G_出庫F.企業CD = G_生産入庫F.企業CD
   AND G_出庫F.店舗CD = G_生産入庫F.店舗CD
   AND G_出庫F.部門CD = G_生産入庫F.部門CD
   AND G_出庫F.生産日 = G_生産入庫F.生産日
   AND G_出庫F.半製品企業食材CD = G_生産入庫F.企業食材CD

/*****************************************************
                       JOIN
 *****************************************************/

--▽▽▽ 生産半製品情報取得 ▽▽▽
 INNER JOIN
       M_企業食材 WITH(NOLOCK)
    ON M_企業食材.企業CD = G_生産入庫F.企業CD
   AND M_企業食材.企業食材CD = G_生産入庫F.企業食材CD
  LEFT JOIN
       M_大分類 M_生産半製品大分類 WITH(NOLOCK)
    ON M_生産半製品大分類.企業CD = G_生産入庫F.企業CD
   AND M_生産半製品大分類.大分類CD = M_企業食材.大分類CD
  LEFT JOIN
       M_中分類 M_生産半製品中分類 WITH(NOLOCK)
    ON M_生産半製品中分類.企業CD = G_生産入庫F.企業CD
   AND M_生産半製品中分類.大分類CD = M_企業食材.大分類CD
   AND M_生産半製品中分類.中分類CD = M_企業食材.中分類CD
  LEFT JOIN
       (SELECT DISTINCT 企業CD, ﾒﾆｭｰCD, レシピ登録数
          FROM M_レシピ WITH(NOLOCK)
         WHERE ﾒﾆｭｰ区分 = 1
           AND 新旧区分 = 0
           AND レシピ区分 = 3
       ) M_レシピ
    ON M_レシピ.企業CD = G_生産入庫F.企業CD
   AND M_レシピ.ﾒﾆｭｰCD = G_生産入庫F.企業食材CD
  LEFT JOIN
       M_単位 M_生産半製品単位 WITH(NOLOCK)
    ON M_生産半製品単位.単位CD = M_企業食材.本部在庫単位

--▽▽▽ 出庫食材情報取得 ▽▽▽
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
            ELSE CASE WHEN VG_在庫DL_企業店舗食材.新仕入先開始日 > G_出庫F.生産日
                      THEN VG_在庫DL_企業店舗食材.単価単位
                      ELSE VG_在庫DL_企業店舗食材.新単価単位
                  END
        END = M_単位.単位CD

--▽▽▽ その他マスタ ▽▽▽
  LEFT JOIN
       M_部門 WITH(NOLOCK)
    ON M_部門.企業CD = G_生産入庫F.企業CD
   AND M_部門.店舗CD = G_生産入庫F.店舗CD
   AND M_部門.部門CD = G_生産入庫F.部門CD
  LEFT JOIN
       M_業態 WITH(NOLOCK)
    ON M_業態.企業CD = G_生産入庫F.企業CD
   AND M_業態.業態CD = VG_在庫DL_企業店舗食材.業態CD
  LEFT JOIN
       M_地区 WITH(NOLOCK)
    ON M_地区.企業CD = G_生産入庫F.企業CD
   AND M_地区.地区CD = VG_在庫DL_企業店舗食材.地区CD

/*****************************************************
                       WHERE
 *****************************************************/
--手動生産入庫分のみ抽出
 WHERE G_生産入庫F.生産区分 = 1--手動


GO

