Imports System.Threading
Imports System.Threading.Tasks

Public NotInheritable Class Client
    Private ReadOnly api As Global.Verdictan.Client

    Public Sub New(url As String, token As String)
        api = New Global.Verdictan.Client(url, token)
    End Sub

    Public Function RequestAsync(method As String, path As String, Optional body As String = Nothing,
                                 Optional ct As CancellationToken = Nothing) As Task(Of Response)
        Return api.RequestAsync(method, path, body, ct)
    End Function

    Public Function AgentsAsync(Optional ct As CancellationToken = Nothing) As Task(Of Response)
        Return api.AgentsAsync(ct)
    End Function

    Public Function GatewaysAsync(Optional ct As CancellationToken = Nothing) As Task(Of Response)
        Return api.GatewaysAsync(ct)
    End Function

    Public Function TeamsAsync(Optional ct As CancellationToken = Nothing) As Task(Of Response)
        Return api.TeamsAsync(ct)
    End Function

    Public Function PoliciesAsync(Optional ct As CancellationToken = Nothing) As Task(Of Response)
        Return api.PoliciesAsync(ct)
    End Function

    Public Function ModelsAsync(Optional ct As CancellationToken = Nothing) As Task(Of Response)
        Return api.ModelsAsync(ct)
    End Function

    Public Function ChatAsync(body As String, Optional ct As CancellationToken = Nothing) As Task(Of Response)
        Return api.ChatAsync(body, ct)
    End Function

    Public Function ResponsesAsync(body As String, Optional ct As CancellationToken = Nothing) As Task(Of Response)
        Return api.ResponsesAsync(body, ct)
    End Function
End Class
