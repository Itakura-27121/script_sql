/************************************************************************
 *  オブジェクト: [VG_在庫DL_棚卸_本部棚卸単価追加0]
 *  備考        : VG_在庫DL_棚卸の項目に加えて、「本部棚卸単価」「本部棚卸金額」を追加。
 *              : "Rev 19.11.5"現在、特定の企業でのみ使用可能なビュー。
 *  更新履歴    : Rev 19.11.5  No.19_029 棚卸ダウンロードの項目追加(s-929) 新規作成 by 川村
 *              : Rev 23.1.13  V2A9-398 棚卸関連機能の改修（s-1172）※先行着手分 吉村
 *              : Rev 23.8.24  V2A9-281 在庫単価計算方法に年別総平均法を追加（s-1110） 鷺山
 ************************************************************************/
if exists (select * from sysobjects where id = object_id('VG_在庫DL_棚卸_本部棚卸単価追加0') and sysstat & 0xf = 2)
	drop view VG_在庫DL_棚卸_本部棚卸単価追加0
GO

CREATE VIEW VG_在庫DL_棚卸_本部棚卸単価追加0

AS

/*****************************************************
                       SELECT
 *****************************************************/
SELECT 
       WORK.作成日時
     , WORK.SESSIONID
     , WORK.サーバー名
     , WORK.企業CD
     , VG_在庫DL_企業店舗食材.企業名称
     , VG_在庫DL_企業店舗食材.地区CD
     , M_地区.地区名称
     , VG_在庫DL_企業店舗食材.業態CD
     , M_業態.業態名称
     , WORK.店舗CD
     , VG_在庫DL_企業店舗食材.自社管理店舗CD
     , VG_在庫DL_企業店舗食材.店舗名称
     , WORK.部門CD
     , IsNull(M_部門.部門名称, '') AS 部門名称
     , WORK.年月日 AS 棚卸日
     --▽▽▽ 棚卸食材情報 ▽▽▽
     , VG_在庫DL_企業店舗食材.大分類CD
     , M_大分類.大分類名称
     , VG_在庫DL_企業店舗食材.中分類CD
     , IsNull(M_中分類.中分類名称, '') AS 中分類名称
     , WORK.企業食材CD AS 食材CD
     , VG_在庫DL_企業店舗食材.企業食材名称 AS 食材名称
     , VG_在庫DL_企業店舗食材.半製品区分
     , WORK.棚卸数量
     , IsNull(M_中間棚卸単位.単位名称, M_棚卸単位.単位名称) AS 棚卸数量単位
     , WORK.変換倍率
     , WORK.[棚卸数量（単価単位）]
     , M_棚卸単位.単位名称 AS 単価単位
     , WORK.棚卸単価
     , WORK.棚卸金額
     , ISNULL(CASE WORK.単価計算区分 
            WHEN 0 THEN WORK.当月末本部最終仕入単価
            WHEN 1 THEN WORK.当月末本部月別総平均単価
            WHEN 2 THEN WORK.マスタ単価	
			WHEN 3 THEN WORK.当月末本部先入先出法単価	 
                   ELSE 0 
       END, 0) AS 本部棚卸単価 
     , ROUND(ISNULL(
            CASE WORK.単価計算区分 
            WHEN 0 THEN WORK.当月末本部最終仕入単価
            WHEN 1 THEN WORK.当月末本部月別総平均単価
            WHEN 2 THEN WORK.マスタ単価		
			WHEN 3 THEN WORK.当月末本部先入先出法単価 
                   ELSE 0 
            END
       , 0) * WORK.[棚卸数量（単価単位）], 0) AS 本部棚卸金額
     , WORK.更新日付

/*****************************************************
                       FROM
 *****************************************************/ 
  FROM W_DL_在庫_棚卸_本部棚卸単価追加 AS WORK WITH(NOLOCK) 

/*****************************************************
                       JOIN
 *****************************************************/

--▽▽▽ 棚卸食材情報取得 ▽▽▽
 INNER JOIN
       VG_在庫DL_企業店舗食材 WITH(NOLOCK)
    ON VG_在庫DL_企業店舗食材.企業CD     = WORK.企業CD
   AND VG_在庫DL_企業店舗食材.店舗CD     = WORK.店舗CD
   AND VG_在庫DL_企業店舗食材.企業食材CD = WORK.企業食材CD
  LEFT JOIN
       M_大分類 WITH(NOLOCK)
    ON M_大分類.企業CD = WORK.企業CD
   AND M_大分類.大分類CD = VG_在庫DL_企業店舗食材.大分類CD
  LEFT JOIN
       M_中分類 WITH(NOLOCK)
    ON M_中分類.企業CD = WORK.企業CD
   AND M_中分類.大分類CD = VG_在庫DL_企業店舗食材.大分類CD
   AND M_中分類.中分類CD = VG_在庫DL_企業店舗食材.中分類CD

--▽▽▽ その他マスタ取得 ▽▽▽
  LEFT JOIN
       M_部門 WITH(NOLOCK)
    ON M_部門.企業CD = WORK.企業CD
   AND M_部門.店舗CD = WORK.店舗CD
   AND M_部門.部門CD = WORK.部門CD
  LEFT JOIN
       M_業態 WITH(NOLOCK)
    ON M_業態.企業CD = WORK.企業CD
   AND M_業態.業態CD = VG_在庫DL_企業店舗食材.業態CD
  LEFT JOIN
       M_地区 WITH(NOLOCK)
    ON M_地区.企業CD = WORK.企業CD
   AND M_地区.地区CD = VG_在庫DL_企業店舗食材.地区CD
  LEFT JOIN
       M_単位 M_中間棚卸単位 WITH(NOLOCK)
    ON M_中間棚卸単位.単位CD = WORK.単位CD
  LEFT JOIN
       M_単位 M_棚卸単位 WITH(NOLOCK)
    ON CASE WHEN VG_在庫DL_企業店舗食材.半製品区分 = 1
            THEN VG_在庫DL_企業店舗食材.本部在庫単位
            ELSE CASE WHEN VG_在庫DL_企業店舗食材.新仕入先開始日 > WORK.年月日
                      THEN VG_在庫DL_企業店舗食材.単価単位
                      ELSE VG_在庫DL_企業店舗食材.新単価単位
                  END
             END = M_棚卸単位.単位CD
/*****************************************************
                       WHERE
 *****************************************************/


GO

