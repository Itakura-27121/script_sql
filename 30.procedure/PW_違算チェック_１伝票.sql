if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PW_違算チェック_１伝票]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PW_違算チェック_１伝票]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE  PROCEDURE PW_違算チェック_１伝票
     @numKigyoCd     numeric(8, 0)
    ,@numDenpyoNo    numeric(8, 0)
AS
BEGIN
/************************************************************************
 *  オブジェクト: [PW_違算チェック_１伝票]
 *  機能概要    : 伝票の違算チェック
 *  引数        : @numKigyoCd     : 企業CD
 *              : @numDenpyoNo    : 企業伝票番号
 *  戻り値      : 正常終了：0  異常終了：-1
 *  備考        : チェック結果は以下テーブルに登録される
 *              :   ・S_違算伝票明細
 *  更新履歴    : Rev 19.3.26 No.18_015 軽減税率対応(s-57) 新規作成 by 鈴木
 ************************************************************************/
    DECLARE @strSQL             NVARCHAR(MAX)   -- SQL文
    
    
    /*
    指定伝票の違算をチェックし、違算が存在する場合はS_違算伝票明細に対象行のデータを登録する。
    逆に違算が無ければ削除する
    DELETE - INSERT
    */
    SET @strSQL = ''
    SET @strSQL = @strSQL + 'DELETE '
    SET @strSQL = @strSQL + '  FROM S_違算伝票明細'
    
    SET @strSQL = @strSQL + ' WHERE '
    
    --SQL実行
    EXEC dbo.P_EXECSQL @agstrQuery, 'PW_違算チェック_１伝票'
    IF @@error = 0
        RETURN 0
    ELSE
        RETURN -1
    
    
    

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
