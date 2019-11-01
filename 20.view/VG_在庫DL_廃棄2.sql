--*************************************************************
--****** オブジェクト : ビュー [dbo].[VG_在庫DL_廃棄2]
--****** 備考         : レシピ展開区分＝2（レシピ展開を実施：自動生産半製品も展開）専用
--****** 更新履歴     : Rev 14.11.5  新規作成 鈴木
--*************************************************************
if exists (select * from sysobjects where id = object_id('VG_在庫DL_廃棄2') and sysstat & 0xf = 2)
	drop view VG_在庫DL_廃棄2
GO

CREATE VIEW VG_在庫DL_廃棄2

AS

/*****************************************************
                       SELECT
 *****************************************************/
SELECT G_食材廃棄F.企業CD
     , VG_在庫DL_企業店舗食材.企業名称
     , VG_在庫DL_企業店舗食材.地区CD
     , M_地区.地区名称
     , VG_在庫DL_企業店舗食材.業態CD
     , M_業態.業態名称
     , G_食材廃棄F.店舗CD
     , M_店舗詳細.自社管理店舗CD
     , VG_在庫DL_企業店舗食材.店舗名称
     , G_食材廃棄F.部門CD
     , IsNull(M_部門.部門名称, '') AS 部門名称
     , G_食材廃棄F.廃棄日 AS 廃棄日
     , G_食材廃棄F.廃棄理由CD
     , M_廃棄理由.廃棄理由名称
     --▽▽▽ 廃棄入力情報 ▽▽▽
     , CASE G_食材廃棄F.ﾒﾆｭｰ区分
            WHEN 0 THEN 2 --ﾒﾆｭｰ廃棄
            WHEN 1 THEN 1 --半製品廃棄
            ELSE 0--食材廃棄
        END AS 廃棄入力区分
     , CASE WHEN G_食材廃棄F.ﾒﾆｭｰ区分 = 2--食材
            THEN G_食材廃棄F.企業食材CD
            ELSE G_食材廃棄F.ﾒﾆｭｰCD
        END AS 廃棄入力対象CD
     , CASE G_食材廃棄F.ﾒﾆｭｰ区分
            WHEN 0 THEN CASE WHEN VG_在庫DL_企業店舗ﾒﾆｭｰ.新予約日 > G_食材廃棄F.廃棄日
                             THEN VG_在庫DL_企業店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称
                             ELSE VG_在庫DL_企業店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称
                         END --ﾒﾆｭｰ名称
            WHEN 1 THEN M_企業食材.企業食材名称  --半製品名称
            ELSE VG_在庫DL_企業店舗食材.企業食材名称    --食材名称
        END 廃棄入力対象名称
     , CASE WHEN G_食材廃棄F.ﾒﾆｭｰ区分 = 2--食材
            THEN G_食材廃棄F.廃棄数量
            ELSE G_ﾒﾆｭｰ廃棄F.廃棄数量
        END AS 廃棄入力数量
     , CASE WHEN G_食材廃棄F.ﾒﾆｭｰ区分 = 0
            THEN '' --ﾒﾆｭｰ ⇒ 単位無し
            ELSE M_単位_廃棄入力.単位名称
        END 廃棄入力数量単位
     , CASE WHEN G_食材廃棄F.ﾒﾆｭｰ区分 = 2--食材
            THEN G_食材廃棄F.廃棄単価
            ELSE CASE WHEN G_ﾒﾆｭｰ廃棄F.廃棄数量 = 0
                      THEN 0
                      ELSE IsNull(G_食材廃棄F_集計.廃棄金額, 0) / G_ﾒﾆｭｰ廃棄F.廃棄数量
                  END 
        END 廃棄入力単価
     , CASE WHEN G_食材廃棄F.ﾒﾆｭｰ区分 = 2--食材
            THEN G_食材廃棄F.廃棄金額
            ELSE IsNull(G_食材廃棄F_集計.廃棄金額, 0)
        END 廃棄入力金額
     --▽▽▽ 出庫食材情報 ▽▽▽
     , VG_在庫DL_企業店舗食材.大分類CD AS 出庫食材大分類CD
     , M_大分類.大分類名称 AS 出庫食材大分類名称
     , VG_在庫DL_企業店舗食材.中分類CD AS 出庫食材中分類CD
     , IsNull(M_中分類.中分類名称, '') AS 出庫食材中分類名称
     , G_食材廃棄F.企業食材CD AS 出庫食材CD
     , VG_在庫DL_企業店舗食材.企業食材名称 AS 出庫食材名称
     , VG_在庫DL_企業店舗食材.半製品区分 AS 出庫食材半製品区分
     , G_食材廃棄F.廃棄数量 AS 出庫食材数量
     , M_単位_出庫.単位名称 AS 出庫食材数量単位
     , G_食材廃棄F.廃棄単価 AS 出庫食材単価
     , G_食材廃棄F.廃棄金額 AS 出庫食材金額
     , G_食材廃棄F.更新日付

/*****************************************************
                       FROM
 *****************************************************/
/*
全出庫食材のうち、自動生産されている食材は抽出対象外とする
*/
  FROM (SELECT 企業CD
             , 店舗CD
             , 部門CD
             , 廃棄日
             , ﾒﾆｭｰ区分
             , ﾒﾆｭｰCD
             , 廃棄理由CD
             , 企業食材CD
             , SUM(廃棄数量) AS 廃棄数量
             , SUM(廃棄金額) AS 廃棄金額
             , 廃棄単価
             , MAX(更新日付) AS 更新日付
          FROM (SELECT 企業CD
                     , 店舗CD
                     , 部門CD
                     , 廃棄日
                     , ﾒﾆｭｰ区分
                     , ﾒﾆｭｰCD
                     , 廃棄理由CD
                     , 企業食材CD
                     , 廃棄数量
                     , 廃棄金額
                     , 廃棄単価
                     , 更新日付
                  FROM G_食材廃棄F WITH(NOLOCK)
                 UNION ALL
                SELECT G_自動生産F_廃棄.企業CD
                     , G_自動生産F_廃棄.店舗CD
                     , G_自動生産F_廃棄.部門CD
                     , G_自動生産F_廃棄.廃棄日
                     , G_自動生産F_廃棄.ﾒﾆｭｰ区分
                     , G_自動生産F_廃棄.ﾒﾆｭｰCD
                     , G_自動生産F_廃棄.廃棄理由CD
                     , G_自動生産F_廃棄.企業食材CD
                     , CASE WHEN 入出庫区分 = 1 THEN -1 ELSE 1 END * 数量 AS 廃棄数量
                     , CASE WHEN 入出庫区分 = 1 THEN -1 ELSE 1 END * 金額 AS 廃棄金額
                     , IsNull(WK_廃棄単価.廃棄単価, G_自動生産F_廃棄.単価) AS 廃棄単価
                     , G_自動生産F_廃棄.更新日付
                  FROM G_自動生産F_廃棄 WITH(NOLOCK)
                  LEFT JOIN
                       (SELECT 企業CD
                             , 店舗CD
                             , 部門CD
                             , 廃棄日
                             , ﾒﾆｭｰ区分
                             , ﾒﾆｭｰCD
                             , 廃棄理由CD
                             , 企業食材CD
                             , MAX(廃棄単価) AS 廃棄単価
                          FROM G_食材廃棄F
                         GROUP BY
                               企業CD
                             , 店舗CD
                             , 部門CD
                             , 廃棄日
                             , ﾒﾆｭｰ区分
                             , ﾒﾆｭｰCD
                             , 廃棄理由CD
                             , 企業食材CD
                       ) WK_廃棄単価
                    ON WK_廃棄単価.企業CD     = G_自動生産F_廃棄.企業CD
                   AND WK_廃棄単価.店舗CD     = G_自動生産F_廃棄.店舗CD
                   AND WK_廃棄単価.部門CD     = G_自動生産F_廃棄.部門CD
                   AND WK_廃棄単価.廃棄日     = G_自動生産F_廃棄.廃棄日
                   AND WK_廃棄単価.ﾒﾆｭｰ区分   = G_自動生産F_廃棄.ﾒﾆｭｰ区分
                   AND WK_廃棄単価.ﾒﾆｭｰCD     = G_自動生産F_廃棄.ﾒﾆｭｰCD
                   AND WK_廃棄単価.廃棄理由CD = G_自動生産F_廃棄.廃棄理由CD
                   AND WK_廃棄単価.企業食材CD = G_自動生産F_廃棄.企業食材CD
               ) WK_廃棄
         GROUP BY
               企業CD
             , 店舗CD
             , 部門CD
             , 廃棄日
             , ﾒﾆｭｰ区分
             , ﾒﾆｭｰCD
             , 廃棄理由CD
             , 企業食材CD
             , 廃棄単価
        HAVING SUM(廃棄数量) <> 0
       ) G_食材廃棄F

/*****************************************************
                       JOIN
 *****************************************************/

--▽▽▽ メニュー・半製品廃棄の『廃棄入力数量』、『廃棄入力金額』を取得 ▽▽▽
  LEFT JOIN
       (SELECT G_食材廃棄F.企業CD
             , G_食材廃棄F.店舗CD
             , G_食材廃棄F.部門CD
             , G_食材廃棄F.廃棄日
             , G_食材廃棄F.廃棄理由CD
             , G_食材廃棄F.ﾒﾆｭｰ区分
             , G_食材廃棄F.ﾒﾆｭｰCD
             , SUM(G_食材廃棄F.廃棄金額) AS 廃棄金額
          FROM G_食材廃棄F WITH(NOLOCK)
         WHERE ﾒﾆｭｰ区分 <> 2--食材廃棄以外
         GROUP BY
               G_食材廃棄F.企業CD
             , G_食材廃棄F.店舗CD
             , G_食材廃棄F.部門CD
             , G_食材廃棄F.廃棄日
             , G_食材廃棄F.廃棄理由CD
             , G_食材廃棄F.ﾒﾆｭｰ区分
             , G_食材廃棄F.ﾒﾆｭｰCD
       ) G_食材廃棄F_集計
    ON G_食材廃棄F.企業CD     = G_食材廃棄F_集計.企業CD
   AND G_食材廃棄F.店舗CD     = G_食材廃棄F_集計.店舗CD
   AND G_食材廃棄F.部門CD     = G_食材廃棄F_集計.部門CD
   AND G_食材廃棄F.廃棄日     = G_食材廃棄F_集計.廃棄日
   AND G_食材廃棄F.廃棄理由CD = G_食材廃棄F_集計.廃棄理由CD
   AND G_食材廃棄F.ﾒﾆｭｰ区分   = G_食材廃棄F_集計.ﾒﾆｭｰ区分
   AND G_食材廃棄F.ﾒﾆｭｰCD     = G_食材廃棄F_集計.ﾒﾆｭｰCD
  LEFT JOIN
       G_ﾒﾆｭｰ廃棄F WITH(NOLOCK)
    ON G_ﾒﾆｭｰ廃棄F.企業CD     = G_食材廃棄F.企業CD
   AND G_ﾒﾆｭｰ廃棄F.店舗CD     = G_食材廃棄F.店舗CD
   AND G_ﾒﾆｭｰ廃棄F.部門CD     = G_食材廃棄F.部門CD
   AND G_ﾒﾆｭｰ廃棄F.廃棄日     = G_食材廃棄F.廃棄日
   AND G_ﾒﾆｭｰ廃棄F.廃棄理由CD = G_食材廃棄F.廃棄理由CD
   AND G_ﾒﾆｭｰ廃棄F.ﾒﾆｭｰ区分   = G_食材廃棄F.ﾒﾆｭｰ区分
   AND G_ﾒﾆｭｰ廃棄F.ﾒﾆｭｰCD     = G_食材廃棄F.ﾒﾆｭｰCD

--▽▽▽ その他マスタ情報を取得 ▽▽▽
  LEFT JOIN
       M_店舗詳細 WITH(NOLOCK)
    ON M_店舗詳細.企業CD = G_食材廃棄F.企業CD
   AND M_店舗詳細.店舗CD = G_食材廃棄F.店舗CD
  LEFT JOIN
       M_部門 WITH(NOLOCK)
    ON M_部門.企業CD = G_食材廃棄F.企業CD
   AND M_部門.店舗CD = G_食材廃棄F.店舗CD
   AND M_部門.部門CD = G_食材廃棄F.部門CD
   LEFT JOIN
       M_廃棄理由 WITH(NOLOCK)
    ON M_廃棄理由.企業CD     = G_食材廃棄F.企業CD
   AND M_廃棄理由.廃棄区分   = CASE WHEN G_食材廃棄F.ﾒﾆｭｰ区分 = 0 THEN 0 ELSE 1 END
   AND M_廃棄理由.廃棄理由CD = G_食材廃棄F.廃棄理由CD
  LEFT JOIN
       VG_在庫DL_企業店舗ﾒﾆｭｰ
    ON VG_在庫DL_企業店舗ﾒﾆｭｰ.企業CD = G_食材廃棄F.企業CD
   AND VG_在庫DL_企業店舗ﾒﾆｭｰ.店舗CD = G_食材廃棄F.店舗CD
   AND VG_在庫DL_企業店舗ﾒﾆｭｰ.ﾒﾆｭｰCD = G_食材廃棄F.ﾒﾆｭｰCD
   AND G_食材廃棄F.ﾒﾆｭｰ区分 = 0 --ﾒﾆｭｰ廃棄

--▽▽▽ 出庫食材情報を取得 ▽▽▽
 INNER JOIN
       VG_在庫DL_企業店舗食材
    ON VG_在庫DL_企業店舗食材.企業CD     = G_食材廃棄F.企業CD
   AND VG_在庫DL_企業店舗食材.店舗CD     = G_食材廃棄F.店舗CD
   AND VG_在庫DL_企業店舗食材.企業食材CD = G_食材廃棄F.企業食材CD
  LEFT JOIN
       M_業態 WITH(NOLOCK)
    ON M_業態.企業CD = G_食材廃棄F.企業CD
   AND M_業態.業態CD = VG_在庫DL_企業店舗食材.業態CD
  LEFT JOIN
       M_地区 WITH(NOLOCK)
    ON M_地区.企業CD = G_食材廃棄F.企業CD
   AND M_地区.地区CD = VG_在庫DL_企業店舗食材.地区CD
  LEFT JOIN
       M_大分類 WITH(NOLOCK)
    ON M_大分類.企業CD = G_食材廃棄F.企業CD
   AND M_大分類.大分類CD = VG_在庫DL_企業店舗食材.大分類CD
  LEFT JOIN
       M_中分類 WITH(NOLOCK)
    ON M_中分類.企業CD = G_食材廃棄F.企業CD
   AND M_中分類.大分類CD = VG_在庫DL_企業店舗食材.大分類CD
   AND M_中分類.中分類CD = VG_在庫DL_企業店舗食材.中分類CD

--▽▽▽ 廃棄入力の数量単位を取得（食材・半製品廃棄のみ） ▽▽▽
  LEFT JOIN
       M_企業食材 WITH(NOLOCK)
    ON M_企業食材.企業CD     = G_食材廃棄F.企業CD
   AND M_企業食材.企業食材CD = G_食材廃棄F.ﾒﾆｭｰCD
   AND G_食材廃棄F.ﾒﾆｭｰ区分  = 1 --半製品廃棄
  LEFT JOIN
       M_単位 M_単位_廃棄入力 WITH(NOLOCK)
    ON CASE WHEN G_食材廃棄F.ﾒﾆｭｰ区分 = 2--食材
            THEN CASE WHEN VG_在庫DL_企業店舗食材.新仕入先開始日 > G_食材廃棄F.廃棄日
                      THEN VG_在庫DL_企業店舗食材.単価単位
                      ELSE VG_在庫DL_企業店舗食材.新単価単位
                  END
            ELSE M_企業食材.本部在庫単位
        END = M_単位_廃棄入力.単位CD

--▽▽▽ 出庫の数量単位を取得 ▽▽▽
  LEFT JOIN
       M_単位 M_単位_出庫 WITH(NOLOCK)
    ON CASE WHEN VG_在庫DL_企業店舗食材.半製品区分 = 1
            THEN VG_在庫DL_企業店舗食材.本部在庫単位
            ELSE CASE WHEN VG_在庫DL_企業店舗食材.新仕入先開始日 > G_食材廃棄F.廃棄日
                      THEN VG_在庫DL_企業店舗食材.単価単位
                      ELSE VG_在庫DL_企業店舗食材.新単価単位
                  END
        END = M_単位_出庫.単位CD

/*****************************************************
                       WHERE
 *****************************************************/



GO

