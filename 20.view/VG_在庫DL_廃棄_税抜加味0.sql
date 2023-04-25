/************************************************************************
 *  オブジェクト: [VG_在庫DL_廃棄_税抜加味0]
 *  備考        : レシピ展開区分＝0（レシピ展開しない）専用
 *              : かつ、単価・金額を税抜単価・税抜金額にする対応の専用
 *              : [VG_在庫DL_廃棄0]を元にRev 23.4.24で新規追加
 *              : 
 *  更新履歴    : Rev 14.11.5  新規作成 鈴木
 *              : Rev 23.4.24  V2A9-398 棚卸関連機能の改修（s-1172）※先行着手分 吉村
 ************************************************************************/
if exists (select * from sysobjects where id = object_id('VG_在庫DL_廃棄_税抜加味0') and sysstat & 0xf = 2)
	drop view VG_在庫DL_廃棄_税抜加味0
GO

CREATE VIEW VG_在庫DL_廃棄_税抜加味0

AS

/*****************************************************
                       SELECT
 *****************************************************/
SELECT G_廃棄F.企業CD
     , M_企業.企業名称
     , M_店舗.地区CD
     , M_地区.地区名称
     , M_店舗.業態CD
     , M_業態.業態名称
     , G_廃棄F.店舗CD
     , M_店舗詳細.自社管理店舗CD
     , M_店舗.店舗名称
     , G_廃棄F.部門CD
     , IsNull(M_部門.部門名称, '') AS 部門名称
     , G_廃棄F.廃棄日 AS 廃棄日
     , G_廃棄F.廃棄理由CD
     , M_廃棄理由.廃棄理由名称
     --▽▽▽ 廃棄入力情報 ▽▽▽
     , CASE G_廃棄F.ﾒﾆｭｰ区分
            WHEN 0 THEN 2 --ﾒﾆｭｰ廃棄
            WHEN 1 THEN 1 --半製品廃棄
            ELSE 0--食材廃棄
        END AS 廃棄入力区分
     , G_廃棄F.廃棄入力対象CD
     , G_廃棄F.廃棄入力対象名称
     , G_廃棄F.廃棄数量 AS 廃棄入力数量
     , IsNull(M_単位.単位名称, '') AS 廃棄入力数量単位
     , G_廃棄F.廃棄単価 AS 廃棄入力単価
     , G_廃棄F.廃棄金額 AS 廃棄入力金額
     --▽▽▽ 出庫食材情報（レシピ展開しない場合はNULL） ▽▽▽
     , Convert(Numeric(4, 0) , NULL) AS 出庫食材大分類CD
     , Convert(Varchar(20)   , NULL) AS 出庫食材大分類名称
     , Convert(Numeric(4, 0) , NULL) AS 出庫食材中分類CD
     , Convert(Varchar(20)   , NULL) AS 出庫食材中分類名称
     , Convert(Varchar(13)   , NULL) AS 出庫食材CD
     , Convert(Varchar(50)   , NULL) AS 出庫食材名称
     , Convert(Numeric(1, 0) , NULL) AS 出庫食材半製品区分
     , Convert(Numeric(10, 3), NULL) AS 出庫食材数量
     , Convert(Varchar(8)    , NULL) AS 出庫食材数量単位
     , Convert(Numeric(9, 2) , NULL) AS 出庫食材単価
     , Convert(Numeric(8, 0) , NULL) AS 出庫食材金額
     , G_廃棄F.更新日付

/*****************************************************
                       FROM
 *****************************************************/
  FROM (--▽▽▽ ﾒﾆｭｰ廃棄 ▽▽▽
        SELECT G_ﾒﾆｭｰ廃棄F.企業CD
             , G_ﾒﾆｭｰ廃棄F.店舗CD
             , G_ﾒﾆｭｰ廃棄F.部門CD
             , G_ﾒﾆｭｰ廃棄F.廃棄日
             , G_ﾒﾆｭｰ廃棄F.廃棄理由CD
             , G_ﾒﾆｭｰ廃棄F.ﾒﾆｭｰ区分
             , G_ﾒﾆｭｰ廃棄F.ﾒﾆｭｰCD AS 廃棄入力対象CD
             , CASE WHEN VG_在庫DL_企業店舗ﾒﾆｭｰ.新予約日 > G_ﾒﾆｭｰ廃棄F.廃棄日
                    THEN VG_在庫DL_企業店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称
                    ELSE VG_在庫DL_企業店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称
                END AS 廃棄入力対象名称
             , G_ﾒﾆｭｰ廃棄F.廃棄数量
             , SUM(IsNull(G_食材廃棄F.廃棄金額, 0)) AS 廃棄金額
             , CASE WHEN G_ﾒﾆｭｰ廃棄F.廃棄数量 = 0
               THEN 0
               ELSE SUM(IsNull(G_食材廃棄F.廃棄金額, 0)) / G_ﾒﾆｭｰ廃棄F.廃棄数量
               END AS 廃棄単価
             , NULL AS 廃棄入力数量単位CD
             , G_ﾒﾆｭｰ廃棄F.更新日付
          FROM G_ﾒﾆｭｰ廃棄F WITH(NOLOCK)
          LEFT JOIN
               VG_在庫DL_企業店舗ﾒﾆｭｰ
            ON VG_在庫DL_企業店舗ﾒﾆｭｰ.企業CD = G_ﾒﾆｭｰ廃棄F.企業CD
           AND VG_在庫DL_企業店舗ﾒﾆｭｰ.店舗CD = G_ﾒﾆｭｰ廃棄F.店舗CD
           AND VG_在庫DL_企業店舗ﾒﾆｭｰ.ﾒﾆｭｰCD = G_ﾒﾆｭｰ廃棄F.ﾒﾆｭｰCD
          LEFT JOIN
               G_食材廃棄F
            ON G_食材廃棄F.企業CD     = G_ﾒﾆｭｰ廃棄F.企業CD
           AND G_食材廃棄F.店舗CD     = G_ﾒﾆｭｰ廃棄F.店舗CD
           AND G_食材廃棄F.部門CD     = G_ﾒﾆｭｰ廃棄F.部門CD
           AND G_食材廃棄F.廃棄日     = G_ﾒﾆｭｰ廃棄F.廃棄日
           AND G_食材廃棄F.廃棄区分   = 0--ﾒﾆｭｰ・半製品廃棄
           AND G_食材廃棄F.ﾒﾆｭｰ区分   = G_ﾒﾆｭｰ廃棄F.ﾒﾆｭｰ区分
           AND G_食材廃棄F.ﾒﾆｭｰCD     = G_ﾒﾆｭｰ廃棄F.ﾒﾆｭｰCD
           AND G_食材廃棄F.廃棄理由CD = G_ﾒﾆｭｰ廃棄F.廃棄理由CD
         WHERE G_ﾒﾆｭｰ廃棄F.ﾒﾆｭｰ区分 = 0--ﾒﾆｭｰ
         GROUP BY
               G_ﾒﾆｭｰ廃棄F.企業CD
             , G_ﾒﾆｭｰ廃棄F.店舗CD
             , G_ﾒﾆｭｰ廃棄F.部門CD
             , G_ﾒﾆｭｰ廃棄F.廃棄日
             , G_ﾒﾆｭｰ廃棄F.廃棄理由CD
             , G_ﾒﾆｭｰ廃棄F.ﾒﾆｭｰ区分
             , G_ﾒﾆｭｰ廃棄F.ﾒﾆｭｰCD
             , CASE WHEN VG_在庫DL_企業店舗ﾒﾆｭｰ.新予約日 > G_ﾒﾆｭｰ廃棄F.廃棄日
                    THEN VG_在庫DL_企業店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称
                    ELSE VG_在庫DL_企業店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称
                END
             , G_ﾒﾆｭｰ廃棄F.廃棄数量
             , G_ﾒﾆｭｰ廃棄F.更新日付
        --▽▽▽ 半製品廃棄 ▽▽▽
         UNION ALL
        SELECT G_ﾒﾆｭｰ廃棄F.企業CD
             , G_ﾒﾆｭｰ廃棄F.店舗CD
             , G_ﾒﾆｭｰ廃棄F.部門CD
             , G_ﾒﾆｭｰ廃棄F.廃棄日
             , G_ﾒﾆｭｰ廃棄F.廃棄理由CD
             , G_ﾒﾆｭｰ廃棄F.ﾒﾆｭｰ区分
             , G_ﾒﾆｭｰ廃棄F.ﾒﾆｭｰCD AS 廃棄入力対象CD
             , VG_在庫DL_企業店舗食材.企業食材名称 AS 廃棄入力対象名称
             , G_ﾒﾆｭｰ廃棄F.廃棄数量
             , SUM(IsNull(G_食材廃棄F.廃棄金額, 0)) AS 廃棄金額
             , CASE WHEN G_ﾒﾆｭｰ廃棄F.廃棄数量 = 0
                    THEN 0
                    ELSE SUM(IsNull(G_食材廃棄F.廃棄金額, 0)) / G_ﾒﾆｭｰ廃棄F.廃棄数量
                END AS 廃棄単価
             , VG_在庫DL_企業店舗食材.本部在庫単位 AS 廃棄入力数量単位CD
             , G_ﾒﾆｭｰ廃棄F.更新日付
          FROM G_ﾒﾆｭｰ廃棄F WITH(NOLOCK)
          LEFT LOOP JOIN
               VG_在庫DL_企業店舗食材
            ON VG_在庫DL_企業店舗食材.企業CD     = G_ﾒﾆｭｰ廃棄F.企業CD
           AND VG_在庫DL_企業店舗食材.店舗CD     = G_ﾒﾆｭｰ廃棄F.店舗CD
           AND VG_在庫DL_企業店舗食材.企業食材CD = G_ﾒﾆｭｰ廃棄F.ﾒﾆｭｰCD
          LEFT JOIN
               G_食材廃棄F
            ON G_食材廃棄F.企業CD     = G_ﾒﾆｭｰ廃棄F.企業CD
           AND G_食材廃棄F.店舗CD     = G_ﾒﾆｭｰ廃棄F.店舗CD
           AND G_食材廃棄F.部門CD     = G_ﾒﾆｭｰ廃棄F.部門CD
           AND G_食材廃棄F.廃棄日     = G_ﾒﾆｭｰ廃棄F.廃棄日
           AND G_食材廃棄F.廃棄区分   = 0--ﾒﾆｭｰ・半製品廃棄
           AND G_食材廃棄F.ﾒﾆｭｰ区分   = G_ﾒﾆｭｰ廃棄F.ﾒﾆｭｰ区分
           AND G_食材廃棄F.ﾒﾆｭｰCD     = G_ﾒﾆｭｰ廃棄F.ﾒﾆｭｰCD
           AND G_食材廃棄F.廃棄理由CD = G_ﾒﾆｭｰ廃棄F.廃棄理由CD
         WHERE G_ﾒﾆｭｰ廃棄F.ﾒﾆｭｰ区分 = 1--半製品
         GROUP BY
               G_ﾒﾆｭｰ廃棄F.企業CD
             , G_ﾒﾆｭｰ廃棄F.店舗CD
             , G_ﾒﾆｭｰ廃棄F.部門CD
             , G_ﾒﾆｭｰ廃棄F.廃棄日
             , G_ﾒﾆｭｰ廃棄F.廃棄理由CD
             , G_ﾒﾆｭｰ廃棄F.ﾒﾆｭｰ区分
             , G_ﾒﾆｭｰ廃棄F.ﾒﾆｭｰCD
             , VG_在庫DL_企業店舗食材.企業食材名称
             , G_ﾒﾆｭｰ廃棄F.廃棄数量
             , VG_在庫DL_企業店舗食材.本部在庫単位
             , G_ﾒﾆｭｰ廃棄F.更新日付
        
        --▽▽▽ 食材廃棄 ▽▽▽
         UNION ALL
        SELECT G_食材廃棄F.企業CD
             , G_食材廃棄F.店舗CD
             , G_食材廃棄F.部門CD
             , G_食材廃棄F.廃棄日
             , G_食材廃棄F.廃棄理由CD
             , G_食材廃棄F.ﾒﾆｭｰ区分
             , G_食材廃棄F.企業食材CD AS 廃棄入力対象CD
             , VG_在庫DL_企業店舗食材.企業食材名称 AS 廃棄入力対象名称
             , G_食材廃棄F.廃棄数量
             , CASE WHEN M_在庫ｺﾝﾄﾛｰﾙ.税込食材単価金額表示区分 = 2 --内税食材の場合税抜にして表示
               THEN dbo.fn_在庫ダウンロード_食材税抜金額(G_食材廃棄F.廃棄単価, G_食材廃棄F.廃棄数量, G_食材廃棄F.廃棄金額, G_食材廃棄F.廃棄日, VG_在庫DL_企業店舗食材.新仕入先開始日, VG_在庫DL_企業店舗食材.旧新消費税区分開始日, VG_在庫DL_企業店舗食材.新新消費税区分開始日, VG_在庫DL_企業店舗食材.旧旧消費税区分, VG_在庫DL_企業店舗食材.旧新消費税区分, VG_在庫DL_企業店舗食材.新旧消費税区分, VG_在庫DL_企業店舗食材.新新消費税区分, VG_在庫DL_企業店舗食材.旧消費税率区分, VG_在庫DL_企業店舗食材.新消費税率区分, VG_在庫DL_企業店舗食材.旧消費税端数処理区分, VG_在庫DL_企業店舗食材.新消費税端数処理区分, M_ｺﾝﾄﾛｰﾙ.新消費税開始日, M_ｺﾝﾄﾛｰﾙ.旧消費税率, M_ｺﾝﾄﾛｰﾙ.新消費税率, M_ｺﾝﾄﾛｰﾙ.旧軽減税率, M_ｺﾝﾄﾛｰﾙ.新軽減税率)
               ELSE G_食材廃棄F.廃棄金額
               END AS 廃棄金額
             , CASE WHEN M_在庫ｺﾝﾄﾛｰﾙ.税込食材単価金額表示区分 = 2 --内税食材の場合税抜にして表示
               THEN dbo.fn_在庫ダウンロード_食材税抜単価(G_食材廃棄F.廃棄単価,                                             G_食材廃棄F.廃棄日, VG_在庫DL_企業店舗食材.新仕入先開始日, VG_在庫DL_企業店舗食材.旧新消費税区分開始日, VG_在庫DL_企業店舗食材.新新消費税区分開始日, VG_在庫DL_企業店舗食材.旧旧消費税区分, VG_在庫DL_企業店舗食材.旧新消費税区分, VG_在庫DL_企業店舗食材.新旧消費税区分, VG_在庫DL_企業店舗食材.新新消費税区分, VG_在庫DL_企業店舗食材.旧消費税率区分, VG_在庫DL_企業店舗食材.新消費税率区分, VG_在庫DL_企業店舗食材.旧消費税端数処理区分, VG_在庫DL_企業店舗食材.新消費税端数処理区分, M_ｺﾝﾄﾛｰﾙ.新消費税開始日, M_ｺﾝﾄﾛｰﾙ.旧消費税率, M_ｺﾝﾄﾛｰﾙ.新消費税率, M_ｺﾝﾄﾛｰﾙ.旧軽減税率, M_ｺﾝﾄﾛｰﾙ.新軽減税率)
               ELSE G_食材廃棄F.廃棄単価
               END AS 廃棄単価
             , CASE WHEN VG_在庫DL_企業店舗食材.新仕入先開始日 > G_食材廃棄F.廃棄日
                    THEN VG_在庫DL_企業店舗食材.単価単位
                    ELSE VG_在庫DL_企業店舗食材.新単価単位
                END AS 廃棄入力数量単位CD
             , G_食材廃棄F.更新日付
          FROM G_食材廃棄F WITH(NOLOCK)
          LEFT LOOP JOIN
               VG_在庫DL_企業店舗食材
            ON VG_在庫DL_企業店舗食材.企業CD     = G_食材廃棄F.企業CD
           AND VG_在庫DL_企業店舗食材.店舗CD     = G_食材廃棄F.店舗CD
           AND VG_在庫DL_企業店舗食材.企業食材CD = G_食材廃棄F.企業食材CD
          LEFT JOIN
               M_ｺﾝﾄﾛｰﾙ WITH(NOLOCK)
            ON M_ｺﾝﾄﾛｰﾙ.ID = 1
          LEFT JOIN
               M_在庫ｺﾝﾄﾛｰﾙ WITH(NOLOCK)
            ON M_在庫ｺﾝﾄﾛｰﾙ.企業CD = G_食材廃棄F.企業CD
         WHERE G_食材廃棄F.廃棄区分 = 1--食材廃棄
       ) G_廃棄F

/*****************************************************
                       JOIN
 *****************************************************/
  LEFT JOIN
       M_企業 WITH(NOLOCK)
    ON M_企業.企業CD = G_廃棄F.企業CD
  LEFT JOIN
       M_店舗 WITH(NOLOCK)
    ON M_店舗.企業CD = G_廃棄F.企業CD
   AND M_店舗.店舗CD = G_廃棄F.店舗CD
  LEFT JOIN
       M_店舗詳細 WITH(NOLOCK)
    ON M_店舗詳細.企業CD = G_廃棄F.企業CD
   AND M_店舗詳細.店舗CD = G_廃棄F.店舗CD
  LEFT JOIN
       M_部門 WITH(NOLOCK)
    ON M_部門.企業CD = G_廃棄F.企業CD
   AND M_部門.店舗CD = G_廃棄F.店舗CD
   AND M_部門.部門CD = G_廃棄F.部門CD
   LEFT JOIN
       M_廃棄理由 WITH(NOLOCK)
    ON M_廃棄理由.企業CD     = G_廃棄F.企業CD
   AND M_廃棄理由.廃棄区分   = CASE WHEN G_廃棄F.ﾒﾆｭｰ区分 = 0 THEN 0 ELSE 1 END
   AND M_廃棄理由.廃棄理由CD = G_廃棄F.廃棄理由CD
  LEFT JOIN
       M_業態 WITH(NOLOCK)
    ON M_業態.企業CD = G_廃棄F.企業CD
   AND M_業態.業態CD = M_店舗.業態CD
  LEFT JOIN
       M_地区 WITH(NOLOCK)
    ON M_地区.企業CD = G_廃棄F.企業CD
   AND M_地区.地区CD = M_店舗.地区CD
  LEFT JOIN
       M_単位 WITH(NOLOCK)
    ON M_単位.単位CD = G_廃棄F.廃棄入力数量単位CD

/*****************************************************
                       WHERE
 *****************************************************/


GO

