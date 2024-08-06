SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
DROP  TRIGGER [dbo].[TR_FDBﾒｰｶｰ登録商品_IN_初回公開日付]
GO


CREATE  TRIGGER [dbo].[TR_FDBﾒｰｶｰ登録商品_IN_初回公開日付]
ON 	[dbo].[M_FDBﾒｰｶｰ登録商品_IN]
FOR INSERT,UPDATE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名      :	[TR_FDBﾒｰｶｰ登録商品_IN_初回公開日付]
■	機能概要	:	[M_FDBﾒｰｶｰ登録商品_IN]の登録・更新時に条件を満たした場合に[初回公開日付]を更新する
■	備考        :
■	更新履歴	: 	Rev 24.7.30  V2A9-98 食の安心情報サービス リニューアル（s-1162） by 村山
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
UPDATE [M_FDBﾒｰｶｰ登録商品_IN] 
SET [初回公開日付] = FORMAT(getdate(), 'yyyy/MM/dd HH:mm:ss') 
FROM [M_FDBﾒｰｶｰ登録商品_IN] 
INNER JOIN ( 
    SELECT
        更新後.[ASPITﾒｰｶｰCD]
        , 更新後.[メーカーコード]
        , 更新後.[メーカープライベートコード]
        , 更新後.[共通商品コード]
        , 更新後.[指定業者CD] 
    FROM INSERTED AS 更新後 
    LEFT JOIN DELETED AS 更新前 
        ON 更新後.[ASPITﾒｰｶｰCD] = 更新前.[ASPITﾒｰｶｰCD] 
        AND 更新後.[メーカーコード] = 更新前.[メーカーコード] 
        AND 更新後.[メーカープライベートコード] = 更新前.[メーカープライベートコード] 
        AND 更新後.[共通商品コード] = 更新前.[共通商品コード] 
        AND 更新後.[指定業者CD] = 更新前.[指定業者CD] 
    WHERE
        (更新後.[非公開ﾌﾗｸﾞ] = 0 AND 更新前.[非公開ﾌﾗｸﾞ] IS NULL) -- 新規レコード登録時
        OR (更新後.[非公開ﾌﾗｸﾞ] = 0 AND 更新前.[非公開ﾌﾗｸﾞ] = 1) -- 非公開フラグが1から0へと変更される時
) AS 更新対象 
    ON [M_FDBﾒｰｶｰ登録商品_IN].[ASPITﾒｰｶｰCD] = 更新対象.[ASPITﾒｰｶｰCD] 
    AND [M_FDBﾒｰｶｰ登録商品_IN].[メーカーコード] = 更新対象.[メーカーコード] 
    AND [M_FDBﾒｰｶｰ登録商品_IN].[メーカープライベートコード] = 更新対象.[メーカープライベートコード] 
    AND [M_FDBﾒｰｶｰ登録商品_IN].[共通商品コード] = 更新対象.[共通商品コード] 
    AND [M_FDBﾒｰｶｰ登録商品_IN].[指定業者CD] = 更新対象.[指定業者CD]

GO

