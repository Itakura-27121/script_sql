if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PN_データ取得_FAX送信]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PN_データ取得_FAX送信]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE PROCEDURE PN_データ取得_FAX送信
     @varSessionID varchar(20)                   /* ｾｯｼｮﾝID */
    ,@varCreateDate varchar(19)                  /* 作成日時 */
    ,@varServerName varchar(20)                  /* サーバー名 */
    ,@numThreadIndex numeric(6,0)                /* スレッドINDEX */
    ,@numHacchuMotoShiiresakiCode numeric(8,0)   /* 発注元仕入先CD */
    ,@varFaxNo varchar(13)                       /* 送信先FAX番号 */
AS
BEGIN

/************************************************************************
 * オブジェクト : ストアドプロシージャ
 * 関数名       : dbo.PN_データ取得_FAX送信
 * 機能概要     : FAX送信サーバーへのPUTファイル作成用データを取得するプロシージャ
 * 引数         : varSessionID                : セッションID
 *              : varCreateDate               : 作成日時
 *              : varServerName               : サーバー名
 *              : numThreadIndex              : スレッドINDEX
 *              : numHacchuMotoShiiresakiCode : 発注元仕入先CD
 *              : varFaxNo                    : 送信先FAX番号（空文字指定で抽出条件より除外）
 * 戻値         : 取得レコード
 * 備考         : 
 * 更新履歴     : Rev 13.5.8   新規作成 by 鈴木
 *              : Rev 13.7.18  実処理を別プロシージャに移行し分岐処理のみとする by 鈴木
 *              : Rev 21.6.23  No.158 仕入先間発注の利用エリア拡大対応（s-889） 引数に発注元仕入先CDを追加 by 鈴木
 ************************************************************************/
Declare @numNaiyouKbn numeric(1, 0) --送信内容区分(1:発注書、2:受注確定書、3:受注確定書(一括送信)

--送信内容区分を取得
SELECT TOP 1 @numNaiyouKbn = 送信内容区分
  FROM WTN_受発注情報送信対象
 WHERE SESSIONID      = @varSessionID
   AND 作成日時       = @varCreateDate
   AND サーバー名     = @varServerName
   AND スレッドINDEX  = @numThreadIndex
   AND 発注元仕入先CD = @numHacchuMotoShiiresakiCode
   AND 送信方法区分   = 1
   AND 送信先         = CASE WHEN @varFaxNo <> '' THEN @varFaxNo ELSE 送信先 END

--送信内容区分に応じて処理を振り分け
IF @numNaiyouKbn = 1 Or @numNaiyouKbn = 2
    EXEC dbo.PN_データ取得_FAX送信_伝票単位 @varSessionID, @varCreateDate, @varServerName, @numThreadIndex, @numHacchuMotoShiiresakiCode, @varFaxNo
ELSE
    EXEC dbo.PN_データ取得_FAX送信_集計 @varSessionID, @varCreateDate, @varServerName, @numThreadIndex, @numHacchuMotoShiiresakiCode, @varFaxNo


END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
