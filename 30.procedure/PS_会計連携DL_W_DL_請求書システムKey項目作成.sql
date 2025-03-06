
CREATE  PROCEDURE PS_会計連携DL_W_DL_請求書システムKey項目作成
    @createDateTime     varchar(19),        /* 作成日時（yyyy/MM/dd HH:mm:ss） */
    @aspitId            varchar(60),        /* AspitID */
    @serverName         varchar(20),        /* サーバー名 */
    @kigyoCode          numeric(8, 0),      /* 処理対象企業CD */
    @targetDateFrom     varchar(10),        /* 処理対象日From（yyyy/MM/dd） */
    @targetDateTo       varchar(10)         /* 処理対象日To（yyyy/MM/dd） */
AS
/************************************************************************
 *  オブジェクト: [PS_会計連携DL_W_DL_請求書システムKey項目作成]
 *  機能概要    : [ASPITDBEXT2019].[aspit_seikyu]から [W_DL_請求書システムKey項目] に伝票単位のデータを登録する。
 *  引数        : @createDateTime        : 作成日時（yyyy/MM/dd HH:mm:ss）
 *              : @aspitID               : AspitID
 *              : @serverName            : サーバー名
 *              : @kigyoCode             : 処理対象企業CD
 *              : @targetDateFrom        : 処理対象日From（yyyy/MM/dd）
 *              : @targetDateTo          : 処理対象日To（yyyy/MM/dd）
 *  戻り値      : エラーコード（正常時 0）
 *  備考        : ★★"[ASPITDBEXT2019].[aspit_seikyu]."とべた書きしている箇所があるため、リリース時は環境に合わせて書き換えの必要有★★
 *  更新履歴    : Rev 24.07.10 V2A9-1078 会計連携ダウンロードタイムアウトレスポンス対応（help-11954） 新規作成 by 森口
 *              : Rev 25.03.05 V2A9-1126 請求書システムのFC対応(営業所出力パターン追加)（s-1376）by 戸田
 ************************************************************************/

SET NoCount ON

DECLARE @intError int	/* エラーコード */

INSERT INTO [W_DL_請求書システムKey項目]
     ( [作成日時]
     , [SESSIONID]
     , [サーバー名]
     , [発行元CD]
     , [発行元営業所CD]
     , [発行先CD]
     , [発行先店舗CD]
     , [発行先部門CD]
     , [取引日付]
     , [伝票番号]
     )
SELECT DISTINCT @createDateTime AS 作成日時
     , @aspitId        AS SESSIONID
     , @serverName     AS サーバー名
     , TASPIT.[発行元CD]
     , TASPIT.[発行元営業所CD]
     , TASPIT.[発行先CD]
     , TASPIT.[発行先店舗CD]
     , TASPIT.[発行先部門CD]
     , FORMAT( TASPIT.[取引日付], 'yyyy/MM/dd' ) AS 取引日付
     , TASPIT.[伝票番号]
  FROM [ASPITDBEXT2019].[aspit_seikyu].[dbo].[T_ASPIT請求明細] AS TASPIT WITH(NOLOCK)
 WHERE TASPIT.[発行元部門CD] = 0
    AND TASPIT.[発行先CD]  = @kigyoCode
    AND TASPIT.発行先科目CD = 0
    AND TASPIT.利用者区分  = 2
    AND TASPIT.[取引日付] between @targetDateFrom and @targetDateTo
    AND EXISTS ( 
    --請求書発行システムで承認完了したデータのみを抽出
        SELECT * 
          FROM [ASPITDBEXT2019].[aspit_seikyu].[dbo].[T_公開請求]  WITH(NOLOCK)
         WHERE TASPIT.発行元CD = [T_公開請求].階層1CD 
           AND TASPIT.請求書番号 = [T_公開請求].請求書番号
           AND [T_公開請求].受取ｽﾃｰﾀｽ = 4
           AND [T_公開請求].最新ﾌﾗｸﾞ = 1
           AND [T_公開請求].削除ﾌﾗｸﾞ = 0
           AND [T_公開請求].受取先利用者区分 =3)
    AND NOT EXISTS ( 
    --受発注と請求書発行システムで消費税計算単位が異なる企業仕入先の場合、データ抽出は行わない
    --『消費税計算単位』=1（企業単位）かつ『請求書出力パターン』＝D（発行元営業所>発行先企業）の場合、消費税計算単位が異なると判断
        SELECT * 
          FROM [ASPITDBEXT2019].[aspit_seikyu].[dbo].[M_請求書発行個別設定]  WITH(NOLOCK)
		  LEFT JOIN M_企業仕入先
		  ON M_企業仕入先.企業ID = [M_請求書発行個別設定].受取階層1CD
         WHERE TASPIT.発行元CD = [M_請求書発行個別設定].階層1CD 
           AND TASPIT.発行先CD = [M_請求書発行個別設定].受取階層1CD
           AND [M_請求書発行個別設定].利用者区分 = 2
           AND [M_請求書発行個別設定].受取利用者区分 = 3
           AND ((M_企業仕入先.消費税計算区分 = 0 
               AND [M_請求書発行個別設定].請求書出力ﾊﾟﾀｰﾝ IN ('D','G','J'))
               OR (M_企業仕入先.消費税計算区分 = 4 
                   AND [M_請求書発行個別設定].請求書出力ﾊﾟﾀｰﾝ IN ('J','K','L'))
               )
              )
SET @intError = @@ERROR
RETURN @intError
