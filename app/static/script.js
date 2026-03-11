const input = document.getElementById("question-input");
const askBtn = document.getElementById("ask-btn");
const loading = document.getElementById("loading");
const errorBox = document.getElementById("error");
const resultSection = document.getElementById("result");
const sqlOutput = document.getElementById("sql-output");
const tableHead = document.getElementById("table-head");
const tableBody = document.getElementById("table-body");
const rowCount = document.getElementById("row-count");
const healthBanner = document.getElementById("health-banner");

// Submit on Enter
input.addEventListener("keydown", (e) => {
    if (e.key === "Enter") submitQuestion();
});

// Fill from suggestion chip
function fillQuestion(el) {
    input.value = el.textContent;
    submitQuestion();
}

// Copy SQL to clipboard
function copySQL() {
    navigator.clipboard.writeText(sqlOutput.textContent);
}

// Health check on load
async function checkHealth() {
    try {
        const res = await fetch("/api/health");
        const data = await res.json();

        const issues = [];
        if (data.database !== "ok") issues.push("Database is not connected");
        if (data.ai_model !== "ok") issues.push("ANTHROPIC_API_KEY is not set");

        if (issues.length > 0) {
            healthBanner.textContent = issues.join(" | ");
            healthBanner.className = "health-banner " + (data.database !== "ok" ? "err" : "warn");
            healthBanner.classList.remove("hidden");
        }
    } catch {
        // Silently ignore health check failures
    }
}

async function submitQuestion() {
    const question = input.value.trim();
    if (!question) return;

    // Reset UI
    errorBox.classList.add("hidden");
    resultSection.classList.add("hidden");
    loading.classList.remove("hidden");
    askBtn.disabled = true;

    try {
        const res = await fetch("/api/query", {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({ question }),
        });

        const data = await res.json();

        if (!res.ok) {
            showError(data.error || "Something went wrong.");
            if (data.sql) {
                sqlOutput.textContent = data.sql;
                document.querySelector(".sql-block").classList.remove("hidden");
            }
            return;
        }

        // Show SQL
        sqlOutput.textContent = data.sql;

        // Build table header
        tableHead.innerHTML = "<tr>" +
            data.columns.map(col => `<th>${escapeHtml(col)}</th>`).join("") +
            "</tr>";

        // Build table body
        tableBody.innerHTML = data.rows.map(row =>
            "<tr>" +
            data.columns.map(col => `<td>${formatValue(row[col])}</td>`).join("") +
            "</tr>"
        ).join("");

        rowCount.textContent = `${data.row_count} row${data.row_count !== 1 ? "s" : ""} returned`;
        resultSection.classList.remove("hidden");

    } catch (err) {
        showError("Failed to connect to server: " + err.message);
    } finally {
        loading.classList.add("hidden");
        askBtn.disabled = false;
    }
}

function showError(msg) {
    errorBox.textContent = msg;
    errorBox.classList.remove("hidden");
}

function escapeHtml(str) {
    const div = document.createElement("div");
    div.textContent = str;
    return div.innerHTML;
}

function formatValue(val) {
    if (val === null || val === undefined) return '<span style="color:#484f58">NULL</span>';
    if (typeof val === "number") return val.toLocaleString();
    return escapeHtml(String(val));
}

// Run health check on page load
checkHealth();
