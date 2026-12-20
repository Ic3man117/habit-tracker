// Habit Tracker - Logic

const habitInput = document.getElementById('habit-input');
const addBtn = document.getElementById('add-btn');
const habitList = document.getElementById('habit-list');
const emptyState = document.getElementById('empty-state');
const todayDateEl = document.getElementById('today-date');
const totalHabitsEl = document.getElementById('total-habits');
const doneTodayEl = document.getElementById('done-today');
const bestStreakEl = document.getElementById('best-streak');

const STORAGE_KEY = 'habit-tracker-v1';
const DATE_KEY = 'habit-tracker-date';

// Load state from localStorage
let habits = JSON.parse(localStorage.getItem(STORAGE_KEY)) || [];
let lastDate = localStorage.getItem(DATE_KEY);

// Initialize
function init() {
  updateTodayDate();
  resetIfNewDay();
  render();
  addBtn.addEventListener('click', addHabit);
  habitInput.addEventListener('keypress', (e) => {
    if (e.key === 'Enter') addHabit();
  });
}

// Show today's date
function updateTodayDate() {
  const now = new Date();
  const options = { weekday: 'long', year: 'numeric', month: 'long', day: 'numeric' };
  todayDateEl.textContent = now.toLocaleDateString(undefined, options);
}

// If it's a new day, reset today's completion (keep streaks)
function resetIfNewDay() {
  const today = todayString();
  if (lastDate !== today) {
    habits.forEach((h) => {
      h.doneToday = false;
    });
    lastDate = today;
    localStorage.setItem(DATE_KEY, today);
    localStorage.setItem(STORAGE_KEY, JSON.stringify(habits));
  }
}

function todayString() {
  const now = new Date();
  return now.toISOString().slice(0, 10); // YYYY-MM-DD
}

function addHabit() {
  const name = habitInput.value.trim();
  if (!name) return;

  habits.push({
    id: Date.now().toString(),
    name,
    doneToday: false,
    streak: 0,
    bestStreak: 0,
    lastDone: null,
  });

  habitInput.value = '';
  save();
  render();
}

function toggleHabit(id) {
  const habit = habits.find((h) => h.id === id);
  if (!habit) return;

  const today = todayString();

  if (!habit.doneToday) {
    // Mark done
    habit.doneToday = true;
    habit.lastDone = today;

    // If last done yesterday, increment streak; otherwise reset to 1
    const yesterday = new Date(Date.now() - 86400000).toISOString().slice(0, 10);
    if (habit.lastDone === yesterday && habit.streak > 0) {
      habit.streak += 1;
    } else {
      habit.streak = 1;
    }

    if (habit.streak > habit.bestStreak) {
      habit.bestStreak = habit.streak;
    }
  } else {
    // Mark not done
    habit.doneToday = false;
  }

  save();
  render();
}

function deleteHabit(id) {
  if (!confirm('Delete this habit?')) return;
  habits = habits.filter((h) => h.id !== id);
  save();
  render();
}

function save() {
  localStorage.setItem(STORAGE_KEY, JSON.stringify(habits));
}

function render() {
  habitList.innerHTML = '';

  const doneCount = habits.filter((h) => h.doneToday).length;

  totalHabitsEl.textContent = habits.length;
  doneTodayEl.textContent = doneCount;

  const best = habits.reduce((max, h) => Math.max(max, h.bestStreak), 0);
  bestStreakEl.textContent = best;

  if (habits.length === 0) {
    emptyState.style.display = 'block';
  } else {
    emptyState.style.display = 'none';
    habits.forEach((habit) => {
      const li = document.createElement('li');
      li.className = `habit-item ${habit.doneToday ? 'done' : ''}`;

      li.innerHTML = `
        <div class="habit-info">
          <span class="habit-name">${escapeHtml(habit.name)}</span>
          <span class="habit-streak">Streak: ${habit.streak} days</span>
        </div>
        <div class="habit-actions">
          <input type="checkbox" class="habit-checkbox" ${habit.doneToday ? 'checked' : ''}>
          <button class="habit-delete" aria-label="Delete ${escapeHtml(habit.name)}">&times;</button>
        </div>
      `;

      const checkbox = li.querySelector('.habit-checkbox');
      checkbox.addEventListener('change', () => toggleHabit(habit.id));

      const delBtn = li.querySelector('.habit-delete');
      delBtn.addEventListener('click', () => deleteHabit(habit.id));

      habitList.appendChild(li);
    });
  }
}

function escapeHtml(text) {
  const div = document.createElement('div');
  div.textContent = text;
  return div.innerHTML;
}

init();
