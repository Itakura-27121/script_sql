/************************************************************************
 *  オブジェクト: [VG_在庫DL_半製品生産0]
 *  備考        : レシピ展開区分＝0（レシピ展開しない）専用
 *              : 
 *  更新履歴    : Rev 14.11.5  新規作成 鈴木
 *              : Rev 23.1.13  V2A9-398 棚卸関連機能の改修（s-1172）※先行着手分 吉村
 ************************************************************************/
if exists (select * from sysobjects where id = object_id('VG_在庫DL_半製品生産0') and sysstat & 0xf = 2)
	drop view VG_在庫DL_半製品生産0
GO

CREATE VIEW VG_在庫DL_半製品生産0

AS

/*****************************************************
                       SELECT
 *****************************************************/
SELECT G_生産入庫F.企業CD
     , M_企業.企業名称
     , M_店舗.地区CD
     , M_地区.地区名称
     , M_店舗.業態CD
     , M_業態.業態名称
     , G_生産入庫F.店舗CD
     , CASE WHEN IsNull(M_店舗詳細.自社管理店舗CD, 0) <> 0
            THEN M_店舗詳細.自社管理店舗CD
            ELSE G_生産入庫F.店舗CD
        END AS 自社管理店舗CD
     , M_店舗.店舗名称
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
     , CASE WHEN M_在庫ｺﾝﾄﾛｰﾙ.税込食材単価金額表示区分 = 2 --内税食材の場合税抜にして表示
       THEN dbo.fn_在庫ダウンロード_食材税抜単価(G_生産入庫F.入庫単価,                                             G_生産入庫F.生産日, VG_在庫DL_企業店舗食材.新仕入先開始日, VG_在庫DL_企業店舗食材.旧新消費税区分開始日, VG_在庫DL_企業店舗食材.新新消費税区分開始日, VG_在庫DL_企業店舗食材.旧旧消費税区分, VG_在庫DL_企業店舗食材.旧新消費税区分, VG_在庫DL_企業店舗食材.新旧消費税区分, VG_在庫DL_企業店舗食材.新新消費税区分, VG_在庫DL_企業店舗食材.旧消費税率区分, VG_在庫DL_企業店舗食材.新消費税率区分, VG_在庫DL_企業店舗食材.旧消費税端数処理区分, VG_在庫DL_企業店舗食材.新消費税端数処理区分, M_ｺﾝﾄﾛｰﾙ.新消費税開始日, M_ｺﾝﾄﾛｰﾙ.旧消費税率, M_ｺﾝﾄﾛｰﾙ.新消費税率, M_ｺﾝﾄﾛｰﾙ.旧軽減税率, M_ｺﾝﾄﾛｰﾙ.新軽減税率)
       ELSE G_生産入庫F.入庫単価
       END AS 生産単価
     , CASE WHEN M_在庫ｺﾝﾄﾛｰﾙ.税込食材単価金額表示区分 = 2 --内税食材の場合税抜にして表示
       THEN dbo.fn_在庫ダウンロード_食材税抜金額(G_生産入庫F.入庫単価, G_生産入庫F.入庫数量, G_生産入庫F.入庫金額, G_生産入庫F.生産日, VG_在庫DL_企業店舗食材.新仕入先開始日, VG_在庫DL_企業店舗食材.旧新消費税区分開始日, VG_在庫DL_企業店舗食材.新新消費税区分開始日, VG_在庫DL_企業店舗食材.旧旧消費税区分, VG_在庫DL_企業店舗食材.旧新消費税区分, VG_在庫DL_企業店舗食材.新旧消費税区分, VG_在庫DL_企業店舗食材.新新消費税区分, VG_在庫DL_企業店舗食材.旧消費税率区分, VG_在庫DL_企業店舗食材.新消費税率区分, VG_在庫DL_企業店舗食材.旧消費税端数処理区分, VG_在庫DL_企業店舗食材.新消費税端数処理区分, M_ｺﾝﾄﾛｰﾙ.新消費税開始日, M_ｺﾝﾄﾛｰﾙ.旧消費税率, M_ｺﾝﾄﾛｰﾙ.新消費税率, M_ｺﾝﾄﾛｰﾙ.旧軽減税率, M_ｺﾝﾄﾛｰﾙ.新軽減税率)
       ELSE G_生産入庫F.入庫金額
       END AS 生産金額
     --▽▽▽ 出庫情報（レシピ展開しない場合はNULLを出力） ▽▽▽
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
     , G_生産入庫F.更新日付

/*****************************************************
                       FROM
 *****************************************************/
  FROM G_生産入庫F WITH(NOLOCK)

/*****************************************************
                       JOIN
 *****************************************************/
  LEFT JOIN
       M_企業 WITH(NOLOCK)
    ON M_企業.企業CD = G_生産入庫F.企業CD
  LEFT JOIN
       M_店舗 WITH(NOLOCK)
    ON M_店舗.企業CD = G_生産入庫F.企業CD
   AND M_店舗.店舗CD = G_生産入庫F.店舗CD
  LEFT JOIN
       M_店舗詳細 WITH(NOLOCK)
    ON M_店舗詳細.企業CD = G_生産入庫F.企業CD
   AND M_店舗詳細.店舗CD = G_生産入庫F.店舗CD
  LEFT JOIN
       M_業態 WITH(NOLOCK)
    ON M_業態.企業CD = G_生産入庫F.企業CD
   AND M_業態.業態CD = M_店舗.業態CD
  LEFT JOIN
       M_地区 WITH(NOLOCK)
    ON M_地区.企業CD = G_生産入庫F.企業CD
   AND M_地区.地区CD = M_店舗.地区CD
  LEFT JOIN
       M_部門 WITH(NOLOCK)
    ON M_部門.企業CD = G_生産入庫F.企業CD
   AND M_部門.店舗CD = G_生産入庫F.店舗CD
   AND M_部門.部門CD = G_生産入庫F.部門CD

--▽▽▽ 生産半製品情報取得 ▽▽▽
 INNER JOIN
       M_企業食材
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
  LEFT JOIN
       VG_在庫DL_企業店舗食材
    ON VG_在庫DL_企業店舗食材.企業CD     = G_生産入庫F.企業CD
   AND VG_在庫DL_企業店舗食材.店舗CD     = G_生産入庫F.店舗CD
   AND VG_在庫DL_企業店舗食材.企業食材CD = G_生産入庫F.企業食材CD
  LEFT JOIN
       M_ｺﾝﾄﾛｰﾙ WITH(NOLOCK)
    ON M_ｺﾝﾄﾛｰﾙ.ID = 1
  LEFT JOIN
       M_在庫ｺﾝﾄﾛｰﾙ WITH(NOLOCK)
    ON M_在庫ｺﾝﾄﾛｰﾙ.企業CD = G_生産入庫F.企業CD

/*****************************************************
                       WHERE
 *****************************************************/
--手動生産入庫分のみ抽出
 WHERE 生産区分 = 1--手動


GO

