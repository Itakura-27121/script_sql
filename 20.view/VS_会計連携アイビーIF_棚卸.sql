--*************************************************************
--****** オブジェクト : ビュー [dbo].[VS_会計連携アイビーIF_棚卸]
--****** 備考         : アイビーの棚卸理論値使用区分が変更される場合はこのビューを修正する必要がある
--****** 更新履歴     : Rev 13.7.4   新規作成 鈴木
--******              : Rev 15.3.17  在庫実績が存在する場合、実績を優先して取得するよう修正 鈴木
--******              : Rev 15.7.16  当月、翌月分の棚卸金額を追加 末永
--*************************************************************
if exists (select * from sysobjects where id = object_id('VS_会計連携アイビーIF_棚卸') and sysstat & 0xf = 2)
	drop view VS_会計連携アイビーIF_棚卸
GO

CREATE VIEW VS_会計連携アイビーIF_棚卸

AS


SELECT WS_会計連携アイビーIF_棚卸.企業CD
     , WS_会計連携アイビーIF_棚卸.店舗CD
     , WS_会計連携アイビーIF_棚卸.部門CD
     , CASE WHEN IsNull(M_店舗詳細.自社管理店舗CD, 0) = 0 THEN WS_会計連携アイビーIF_棚卸.店舗CD ELSE M_店舗詳細.自社管理店舗CD END AS 自社管理店舗CD
     , Replace(WS_会計連携アイビーIF_棚卸.年月,'/','') AS 年月
	 , Convert(Numeric(38,0)
	           , SUM(CASE WHEN WS_会計連携アイビーIF_棚卸.当月末棚卸金額 Is Null
	                      THEN IsNull(G_棚卸F.棚卸数, WS_会計連携アイビーIF_棚卸.当月末棚卸数) * WS_会計連携アイビーIF_棚卸.当月末最終仕入単価
		                  ELSE IsNull(G_棚卸F.棚卸金額, WS_会計連携アイビーIF_棚卸.当月末棚卸金額)
                      END 
					)
		      ) AS 棚卸金額
     , RIGHT(dbo.fn_GetGetsudoHanni2(WS_会計連携アイビーIF_棚卸.年月, M_企業.決算日, M_企業.月度フラグ), 10) AS 年月日
  FROM WS_会計連携アイビーIF_棚卸
  LEFT JOIN M_企業
    ON M_企業.企業CD = WS_会計連携アイビーIF_棚卸.企業CD
  LEFT JOIN G_棚卸F
    ON G_棚卸F.企業CD = 54121868
   AND G_棚卸F.店舗CD = WS_会計連携アイビーIF_棚卸.店舗CD
   AND G_棚卸F.部門CD = WS_会計連携アイビーIF_棚卸.部門CD
   AND G_棚卸F.年月日 = RIGHT(dbo.fn_GetGetsudoHanni2(WS_会計連携アイビーIF_棚卸.年月, M_企業.決算日, M_企業.月度フラグ), 10)
   AND G_棚卸F.企業食材CD = WS_会計連携アイビーIF_棚卸.企業食材CD
  LEFT JOIN M_店舗詳細
    ON M_店舗詳細.企業CD = WS_会計連携アイビーIF_棚卸.企業CD
   AND M_店舗詳細.店舗CD = WS_会計連携アイビーIF_棚卸.店舗CD
 WHERE WS_会計連携アイビーIF_棚卸.企業CD = 54121868
   AND CASE WHEN WS_会計連携アイビーIF_棚卸.当月末棚卸金額 Is Null
	        THEN IsNull(G_棚卸F.棚卸数, WS_会計連携アイビーIF_棚卸.当月末棚卸数) * WS_会計連携アイビーIF_棚卸.当月末最終仕入単価
			ELSE IsNull(G_棚卸F.棚卸金額, WS_会計連携アイビーIF_棚卸.当月末棚卸金額)
        END > 0
 GROUP BY
       WS_会計連携アイビーIF_棚卸.企業CD
     , WS_会計連携アイビーIF_棚卸.店舗CD
     , WS_会計連携アイビーIF_棚卸.部門CD
     , WS_会計連携アイビーIF_棚卸.年月
     , M_店舗詳細.自社管理店舗CD
     , M_企業.決算日
     , M_企業.月度フラグ



GO

